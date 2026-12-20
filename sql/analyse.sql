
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
    TO_CHAR(d.date_complete, 'YYYY-MM') AS annee_mois,
    ROUND(SUM(f.prix), 2) AS chiffre_affaires
FROM dw.fact_ventes f
JOIN dw.dim_date d
    ON f.date_achat_key = d.date_key
WHERE d.date_complete IS NOT NULL
GROUP BY TO_CHAR(d.date_complete, 'YYYY-MM')
ORDER BY annee_mois;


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
    ROUND(AVG(f.delivery_days), 2)
        AS delai_moyen_jours
FROM dw.fact_commandes f
JOIN dw.dim_statut s
    ON f.statut_key = s.statut_key
WHERE s.order_status = 'delivered'
    AND f.delivery_days IS NOT NULL;


-- Q14. Nombre de commandes en retard

-- Q14. Nombre de commandes en retard

SELECT
    COUNT(*) AS nb_commandes_en_retard
FROM dw.fact_commandes f
JOIN dw.dim_statut s
    ON f.statut_key = s.statut_key
WHERE s.order_status = 'delivered'
    AND f.delay_days > 0;


-- Q15. Taux de retard

SELECT
    COUNT(*) AS nb_livraisons_evaluables,

    COUNT(*) FILTER (
        WHERE f.delay_days > 0
    ) AS nb_retards,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.delay_days > 0
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS taux_retard_pct

FROM dw.fact_commandes f
JOIN dw.dim_statut s
    ON f.statut_key = s.statut_key
WHERE s.order_status = 'delivered'
    AND f.delay_days IS NOT NULL;


-- Q16. Les 5 Etats les moins bien servis
-- Classement selon le taux de retard

SELECT
    g.etat,

    COUNT(*) AS nb_livraisons_evaluables,

    ROUND(AVG(f.delivery_days), 2)
        AS delai_moyen_jours,

    COUNT(*) FILTER (
        WHERE f.delay_days > 0
    ) AS nb_retards,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.delay_days > 0
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS taux_retard_pct

FROM dw.fact_commandes f
JOIN dw.dim_geographie g
    ON f.geographie_client_key = g.geographie_key
JOIN dw.dim_statut s
    ON f.statut_key = s.statut_key

WHERE s.order_status = 'delivered'
    AND f.delay_days IS NOT NULL
    AND g.etat <> 'ZZ'

GROUP BY g.etat

ORDER BY taux_retard_pct DESC,
         nb_livraisons_evaluables DESC,
         g.etat

LIMIT 5;


-- Q17. Evolution mensuelle du delai de livraison

-- Q17. Evolution mensuelle du delai de livraison

SELECT
    TO_CHAR(d.date_complete, 'YYYY-MM') AS annee_mois,
    COUNT(*) AS nb_commandes,
    ROUND(AVG(f.delivery_days), 2)
        AS delai_moyen_jours

FROM dw.fact_commandes f
JOIN dw.dim_date d
    ON f.date_achat_key = d.date_key
JOIN dw.dim_statut s
    ON f.statut_key = s.statut_key

WHERE s.order_status = 'delivered'
    AND f.delivery_days IS NOT NULL
    AND d.date_complete IS NOT NULL

GROUP BY TO_CHAR(d.date_complete, 'YYYY-MM')
ORDER BY annee_mois;


-- Q18. Total des frais de livraison

SELECT
    ROUND(SUM(frais_transport), 2)
        AS total_frais_livraison
FROM dw.fact_commandes;


-- Q19. Livraisons non evaluables

SELECT
    COUNT(*) AS nb_livraisons_non_evaluables
FROM dw.fact_commandes f
JOIN dw.dim_statut s
    ON f.statut_key = s.statut_key
WHERE s.order_status = 'delivered'
    AND f.delay_days IS NULL;


-- =====================================================
-- Axe 3 : Satisfaction client
-- =====================================================


-- Q20. Note moyenne globale

SELECT
    COUNT(review_score) AS nb_commandes_notees,
    ROUND(AVG(review_score), 2) AS note_moyenne
FROM dw.fact_commandes
WHERE review_score IS NOT NULL;


-- Q21. Distribution des notes

SELECT
    review_score,
    COUNT(*) AS nb_commandes,
    ROUND(
        100.0 * COUNT(*) /
        NULLIF(SUM(COUNT(*)) OVER (), 0),
        2
    ) AS pourcentage
FROM dw.fact_commandes
WHERE review_score IS NOT NULL
GROUP BY review_score
ORDER BY review_score;


-- Q22. Nombre de commandes mecontentes

SELECT
    COUNT(*) AS nb_commandes_mecontentes
FROM dw.fact_commandes
WHERE review_score <= 2;


-- Q23. Taux de mecontentement

SELECT
    COUNT(review_score) AS nb_commandes_notees,

    COUNT(*) FILTER (
        WHERE review_score <= 2
    ) AS nb_commandes_mecontentes,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE review_score <= 2
        ) / NULLIF(COUNT(review_score), 0),
        2
    ) AS taux_mecontentement_pct

FROM dw.fact_commandes;


-- Q24. Satisfaction avec et sans retard

SELECT
    CASE
        WHEN f.delay_days > 0
            THEN 'Avec retard'
        ELSE 'Sans retard'
    END AS type_livraison,

    COUNT(*) AS nb_commandes_notees,
    ROUND(AVG(f.review_score), 2) AS note_moyenne

FROM dw.fact_commandes f
JOIN dw.dim_statut s
    ON f.statut_key = s.statut_key

WHERE s.order_status = 'delivered'
    AND f.review_score IS NOT NULL
    AND f.delay_days IS NOT NULL

GROUP BY 1
ORDER BY 1;


-- Q25. Satisfaction selon les tranches de retard

WITH tranches AS (
    SELECT
        f.review_score,

        CASE
            WHEN f.delay_days <= 0 THEN 1
            WHEN f.delay_days <= 3 THEN 2
            WHEN f.delay_days <= 7 THEN 3
            ELSE 4
        END AS tranche

    FROM dw.fact_commandes f
    JOIN dw.dim_statut s
        ON f.statut_key = s.statut_key

    WHERE s.order_status = 'delivered'
        AND f.review_score IS NOT NULL
        AND f.delay_days IS NOT NULL
)

SELECT
    CASE tranche
        WHEN 1 THEN '0 jour'
        WHEN 2 THEN '1 a 3 jours'
        WHEN 3 THEN '4 a 7 jours'
        WHEN 4 THEN 'Plus de 7 jours'
    END AS tranche_retard,

    COUNT(*) AS nb_commandes_notees,

    ROUND(AVG(review_score), 2) AS note_moyenne,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE review_score <= 2
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS taux_mecontentement_pct

FROM tranches
GROUP BY tranche
ORDER BY tranche;


-- Q26. Satisfaction par Etat du client

SELECT
    g.etat,
    COUNT(*) AS nb_commandes_notees,
    ROUND(AVG(f.review_score), 2) AS note_moyenne

FROM dw.fact_commandes f
JOIN dw.dim_geographie g
    ON f.geographie_client_key = g.geographie_key

WHERE f.review_score IS NOT NULL
    AND g.etat <> 'ZZ'

GROUP BY g.etat
ORDER BY note_moyenne ASC, g.etat;


-- Q27. Satisfaction par categorie de produit
-- Deduplication des commandes par categorie

WITH commandes_categories AS (
    SELECT DISTINCT
        f.order_id,
        p.categorie_anglais

    FROM dw.fact_ventes f
    JOIN dw.dim_produit p
        ON f.produit_key = p.produit_key
)

SELECT
    c.categorie_anglais,
    COUNT(*) AS nb_commandes_notees,
    ROUND(AVG(f.review_score), 2) AS note_moyenne

FROM commandes_categories c
JOIN dw.fact_commandes f
    ON c.order_id = f.order_id

WHERE f.review_score IS NOT NULL

GROUP BY c.categorie_anglais
ORDER BY note_moyenne ASC,
         c.categorie_anglais;


-- Q28. Evolution mensuelle de la satisfaction

-- Q28. Evolution mensuelle de la satisfaction

SELECT
    TO_CHAR(d.date_complete, 'YYYY-MM') AS annee_mois,
    COUNT(*) AS nb_commandes_notees,
    ROUND(AVG(f.review_score), 2) AS note_moyenne

FROM dw.fact_commandes f
JOIN dw.dim_date d
    ON f.date_achat_key = d.date_key

WHERE f.review_score IS NOT NULL
    AND d.date_complete IS NOT NULL

GROUP BY TO_CHAR(d.date_complete, 'YYYY-MM')
ORDER BY annee_mois;


-- =====================================================
-- Axe 4 : Performance des vendeurs
-- =====================================================


-- Q29. Nombre de vendeurs actifs dans les ventes

SELECT
    COUNT(DISTINCT vendeur_key) AS nb_vendeurs
FROM dw.fact_ventes;


-- Q30. Chiffre d'affaires par vendeur

SELECT
    v.seller_id,
    COUNT(DISTINCT f.order_id) AS nb_commandes,
    COUNT(*) AS nb_articles,
    ROUND(SUM(f.prix), 2) AS chiffre_affaires

FROM dw.fact_ventes f
JOIN dw.dim_vendeur v
    ON f.vendeur_key = v.vendeur_key

GROUP BY v.seller_id
ORDER BY chiffre_affaires DESC;


-- Q31. Top 10 des vendeurs par chiffre d'affaires

SELECT
    v.seller_id,
    COUNT(DISTINCT f.order_id) AS nb_commandes,
    ROUND(SUM(f.prix), 2) AS chiffre_affaires

FROM dw.fact_ventes f
JOIN dw.dim_vendeur v
    ON f.vendeur_key = v.vendeur_key

GROUP BY v.seller_id
ORDER BY chiffre_affaires DESC, v.seller_id
LIMIT 10;


-- Q32. Classement des vendeurs par Etat
-- Utilisation de RANK()

WITH ventes_vendeurs AS (
    SELECT
        v.seller_id,
        g.etat,
        SUM(f.prix) AS chiffre_affaires,
        COUNT(DISTINCT f.order_id) AS nb_commandes

    FROM dw.fact_ventes f
    JOIN dw.dim_vendeur v
        ON f.vendeur_key = v.vendeur_key
    JOIN dw.dim_geographie g
        ON f.geographie_vendeur_key = g.geographie_key

    WHERE g.etat <> 'ZZ'

    GROUP BY v.seller_id, g.etat
)

SELECT
    seller_id,
    etat,
    ROUND(chiffre_affaires, 2) AS chiffre_affaires,
    nb_commandes,

    RANK() OVER (
        PARTITION BY etat
        ORDER BY chiffre_affaires DESC
    ) AS rang_regional

FROM ventes_vendeurs
ORDER BY etat, rang_regional, seller_id;


-- Q33. Note moyenne par vendeur
-- Une seule ligne par couple vendeur-commande

WITH vendeur_commandes AS (
    SELECT DISTINCT
        vendeur_key,
        order_id
    FROM dw.fact_ventes
)

SELECT
    v.seller_id,
    COUNT(*) AS nb_commandes,
    COUNT(f.review_score) AS nb_commandes_notees,
    ROUND(AVG(f.review_score), 2) AS note_moyenne

FROM vendeur_commandes vc
JOIN dw.dim_vendeur v
    ON vc.vendeur_key = v.vendeur_key
JOIN dw.fact_commandes f
    ON vc.order_id = f.order_id

GROUP BY v.seller_id
ORDER BY note_moyenne DESC NULLS LAST;


-- Q34. Identification des vendeurs a surveiller
-- Au moins 20 commandes et note moyenne < 3

WITH vendeur_commandes AS (
    SELECT DISTINCT
        vendeur_key,
        order_id
    FROM dw.fact_ventes
)

SELECT
    v.seller_id,
    COUNT(*) AS nb_commandes,
    COUNT(f.review_score) AS nb_commandes_notees,
    ROUND(AVG(f.review_score), 2) AS note_moyenne

FROM vendeur_commandes vc
JOIN dw.dim_vendeur v
    ON vc.vendeur_key = v.vendeur_key
JOIN dw.fact_commandes f
    ON vc.order_id = f.order_id

GROUP BY v.seller_id

HAVING COUNT(*) >= 20
    AND AVG(f.review_score) < 3

ORDER BY note_moyenne ASC,
         nb_commandes DESC;


-- Q35. Repartition du chiffre d'affaires
-- par Etat du vendeur

SELECT
    g.etat,
    COUNT(DISTINCT f.vendeur_key) AS nb_vendeurs,
    COUNT(DISTINCT f.order_id) AS nb_commandes,
    ROUND(SUM(f.prix), 2) AS chiffre_affaires

FROM dw.fact_ventes f
JOIN dw.dim_geographie g
    ON f.geographie_vendeur_key = g.geographie_key

WHERE g.etat <> 'ZZ'

GROUP BY g.etat
ORDER BY chiffre_affaires DESC;


-- Q36. Part du chiffre d'affaires par vendeur

SELECT
    v.seller_id,
    ROUND(SUM(f.prix), 2) AS chiffre_affaires,

    ROUND(
        100.0 * SUM(f.prix) /
        NULLIF(SUM(SUM(f.prix)) OVER (), 0),
        2
    ) AS part_ca_pct

FROM dw.fact_ventes f
JOIN dw.dim_vendeur v
    ON f.vendeur_key = v.vendeur_key

GROUP BY v.seller_id
ORDER BY chiffre_affaires DESC;

