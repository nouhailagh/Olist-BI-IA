
-- =====================================================
-- PROJET OLIST BI & IA
-- Responsable BI & Analytics : Sara Hadi
-- Axe 1 : Performance commerciale
-- =====================================================


-- Q1. Chiffre d'affaires brut
-- Tous les statuts, hors frais de livraison

SELECT
    ROUND(SUM(prix), 2) AS ca_brut
FROM dw.fact_ventes;


-- Q2. Chiffre d'affaires livré
-- Uniquement les commandes livrées

SELECT
    ROUND(SUM(f.prix), 2) AS ca_livre
FROM dw.fact_ventes f
JOIN dw.dim_statut s
    ON f.statut_key = s.statut_key
WHERE s.order_status = 'delivered';


-- Q3. Nombre de commandes commerciales
-- Commandes contenant au moins un article

SELECT
    COUNT(DISTINCT order_id) AS nb_commandes
FROM dw.fact_ventes;


-- Q4. Nombre global de commandes
-- Y compris les commandes sans article

SELECT
    COUNT(*) AS nb_commandes_global
FROM dw.fact_commandes;


-- Q5. Panier moyen brut

SELECT
    ROUND(
        SUM(prix) /
        NULLIF(COUNT(DISTINCT order_id), 0),
        2
    ) AS panier_moyen
FROM dw.fact_ventes;


-- Q6. Evolution mensuelle du chiffre d'affaires

SELECT
    d.annee_mois,
    ROUND(SUM(f.prix), 2) AS chiffre_affaires
FROM dw.fact_ventes f
JOIN dw.dim_date d
    ON f.date_achat_key = d.date_key
WHERE d.date_complete IS NOT NULL
GROUP BY d.annee_mois
ORDER BY d.annee_mois;


-- Q7. Croissance mensuelle avec LAG

WITH ventes_mensuelles AS (
    SELECT
        DATE_TRUNC('month', d.date_complete)::date AS mois,
        SUM(f.prix) AS ca
    FROM dw.fact_ventes f
    JOIN dw.dim_date d
        ON f.date_achat_key = d.date_key
    WHERE d.date_complete IS NOT NULL
    GROUP BY DATE_TRUNC('month', d.date_complete)::date
),
comparaison AS (
    SELECT
        mois,
        ca,
        LAG(ca) OVER (ORDER BY mois) AS ca_precedent,
        LAG(mois) OVER (ORDER BY mois) AS mois_precedent
    FROM ventes_mensuelles
)
SELECT
    mois,
    ROUND(ca, 2) AS ca_actuel,
    ROUND(ca_precedent, 2) AS ca_precedent,
    CASE
        WHEN mois_precedent = (mois - INTERVAL '1 month')::date
        THEN ROUND(
            100.0 * (ca - ca_precedent) /
            NULLIF(ca_precedent, 0),
            2
        )
    END AS croissance_pct
FROM comparaison
ORDER BY mois;


-- Q8. Top 10 des categories par chiffre d'affaires

SELECT
    p.categorie_anglais,
    ROUND(SUM(f.prix), 2) AS chiffre_affaires,
    COUNT(DISTINCT f.order_id) AS nb_commandes
FROM dw.fact_ventes f
JOIN dw.dim_produit p
    ON f.produit_key = p.produit_key
GROUP BY p.categorie_anglais
ORDER BY chiffre_affaires DESC,
         p.categorie_anglais
LIMIT 10;


-- Q9. Part du chiffre d'affaires par categorie

SELECT
    p.categorie_anglais,
    ROUND(SUM(f.prix), 2) AS chiffre_affaires,
    ROUND(
        100.0 * SUM(f.prix) /
        NULLIF(SUM(SUM(f.prix)) OVER (), 0),
        2
    ) AS part_ca_pct
FROM dw.fact_ventes f
JOIN dw.dim_produit p
    ON f.produit_key = p.produit_key
GROUP BY p.categorie_anglais
ORDER BY chiffre_affaires DESC;


-- Q10. Chiffre d'affaires par Etat du client

SELECT
    g.etat,
    ROUND(SUM(f.prix), 2) AS chiffre_affaires,
    COUNT(DISTINCT f.order_id) AS nb_commandes
FROM dw.fact_ventes f
JOIN dw.dim_geographie g
    ON f.geographie_client_key = g.geographie_key
GROUP BY g.etat
ORDER BY chiffre_affaires DESC;


-- Q11. Agregation multidimensionnelle avec ROLLUP

SELECT
    CASE
        WHEN GROUPING(d.annee) = 1 THEN 'TOTAL'
        ELSE COALESCE(d.annee::text, 'Unknown')
    END AS annee,
    CASE
        WHEN GROUPING(d.mois) = 1 THEN 'TOTAL'
        ELSE COALESCE(d.mois::text, 'Unknown')
    END AS mois,
    ROUND(SUM(f.prix), 2) AS chiffre_affaires,
    COUNT(DISTINCT f.order_id) AS nb_commandes
FROM dw.fact_ventes f
JOIN dw.dim_date d
    ON f.date_achat_key = d.date_key
GROUP BY ROLLUP(d.annee, d.mois)
ORDER BY d.annee, d.mois;


-- =====================================================
-- Axe 2 : Performance logistique
-- =====================================================


-- Q12. Nombre de commandes livrees

SELECT
    COUNT(*) AS nb_commandes_livrees
FROM dw.fact_commandes f
JOIN dw.dim_statut s
    ON f.statut_key = s.statut_key
WHERE s.order_status = 'delivered';


-- Q13. Delai moyen de livraison

SELECT
    ROUND(AVG(f.delai_livraison), 2)
        AS delai_moyen_jours
FROM dw.fact_commandes f
JOIN dw.dim_statut s
    ON f.statut_key = s.statut_key
WHERE s.order_status = 'delivered'
    AND f.delai_livraison IS NOT NULL;


-- Q14. Nombre de commandes en retard

SELECT
    COUNT(*) AS nb_commandes_en_retard
FROM dw.fact_commandes f
JOIN dw.dim_statut s
    ON f.statut_key = s.statut_key
WHERE s.order_status = 'delivered'
    AND f.retard_livraison > 0;


-- Q15. Taux de retard

SELECT
    COUNT(*) AS nb_livraisons_evaluables,

    COUNT(*) FILTER (
        WHERE f.retard_livraison > 0
    ) AS nb_retards,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.retard_livraison > 0
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS taux_retard_pct

FROM dw.fact_commandes f
JOIN dw.dim_statut s
    ON f.statut_key = s.statut_key
WHERE s.order_status = 'delivered'
    AND f.retard_livraison IS NOT NULL;


-- Q16. Les 5 Etats les moins bien servis
-- Classement selon le taux de retard

SELECT
    g.etat,

    COUNT(*) AS nb_livraisons_evaluables,

    ROUND(AVG(f.delai_livraison), 2)
        AS delai_moyen_jours,

    COUNT(*) FILTER (
        WHERE f.retard_livraison > 0
    ) AS nb_retards,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.retard_livraison > 0
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS taux_retard_pct

FROM dw.fact_commandes f
JOIN dw.dim_geographie g
    ON f.geographie_client_key = g.geographie_key
JOIN dw.dim_statut s
    ON f.statut_key = s.statut_key

WHERE s.order_status = 'delivered'
    AND f.retard_livraison IS NOT NULL
    AND g.etat <> 'ZZ'

GROUP BY g.etat

ORDER BY taux_retard_pct DESC,
         nb_livraisons_evaluables DESC,
         g.etat

LIMIT 5;


-- Q17. Evolution mensuelle du delai de livraison

SELECT
    d.annee_mois,
    COUNT(*) AS nb_commandes,
    ROUND(AVG(f.delai_livraison), 2)
        AS delai_moyen_jours

FROM dw.fact_commandes f
JOIN dw.dim_date d
    ON f.date_achat_key = d.date_key
JOIN dw.dim_statut s
    ON f.statut_key = s.statut_key

WHERE s.order_status = 'delivered'
    AND f.delai_livraison IS NOT NULL
    AND d.date_complete IS NOT NULL

GROUP BY d.annee_mois
ORDER BY d.annee_mois;


-- Q18. Total des frais de livraison

SELECT
    ROUND(SUM(frais_port), 2)
        AS total_frais_livraison
FROM dw.fact_ventes;


-- Q19. Livraisons non evaluables

SELECT
    COUNT(*) AS nb_livraisons_non_evaluables
FROM dw.fact_commandes f
JOIN dw.dim_statut s
    ON f.statut_key = s.statut_key
WHERE s.order_status = 'delivered'
    AND f.retard_livraison IS NULL;

