-- ==================================================
-- PROJET OLIST BI & IA
-- ETAPE : VALIDATION FINALE DU DATA WAREHOUSE
-- RESPONSABLE : INSAF - DATA ENGINEERING
-- ==================================================


-- ==================================================
-- 1. VALIDATION DES VOLUMES
-- ==================================================

SELECT 'dim_date' AS table_name, COUNT(*) AS total
FROM dw.dim_date

UNION ALL
SELECT 'dim_geographie', COUNT(*)
FROM dw.dim_geographie

UNION ALL
SELECT 'dim_client', COUNT(*)
FROM dw.dim_client

UNION ALL
SELECT 'dim_produit', COUNT(*)
FROM dw.dim_produit

UNION ALL
SELECT 'dim_vendeur', COUNT(*)
FROM dw.dim_vendeur

UNION ALL
SELECT 'dim_statut', COUNT(*)
FROM dw.dim_statut

UNION ALL
SELECT 'fact_ventes', COUNT(*)
FROM dw.fact_ventes

UNION ALL
SELECT 'fact_commandes', COUNT(*)
FROM dw.fact_commandes;


-- ==================================================
-- 2. VALIDATION DU GRAIN ET DES DOUBLONS
-- ==================================================

SELECT
    order_id,
    order_item_id,
    COUNT(*) AS occurrences
FROM dw.fact_ventes
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

SELECT
    order_id,
    COUNT(*) AS occurrences
FROM dw.fact_commandes
GROUP BY order_id
HAVING COUNT(*) > 1;


-- ==================================================
-- 3. VALIDATION FINANCIERE
-- ==================================================

WITH comparaison AS (
    SELECT
        'ventes' AS indicateur,
        (SELECT SUM(price) FROM src.order_items)
            AS montant_source,
        (SELECT SUM(prix) FROM dw.fact_ventes)
            AS montant_dw

    UNION ALL

    SELECT
        'transport',
        (SELECT SUM(freight_value) FROM src.order_items),
        (SELECT SUM(frais_transport) FROM dw.fact_ventes)

    UNION ALL

    SELECT
        'paiements',
        (SELECT SUM(payment_value) FROM src.payments),
        (SELECT SUM(montant_paiement)
         FROM dw.fact_commandes)
)
SELECT
    indicateur,
    montant_source,
    montant_dw,
    montant_dw - montant_source AS ecart,
    CASE
        WHEN montant_source = montant_dw THEN 'OK'
        ELSE 'ERREUR'
    END AS resultat
FROM comparaison;


-- ==================================================
-- 4. VALIDATION DE L'INTEGRITE REFERENTIELLE
-- ==================================================

SELECT
    'ventes_client' AS controle,
    COUNT(*) AS anomalies
FROM dw.fact_ventes f
LEFT JOIN dw.dim_client d
    ON f.client_key = d.client_key
WHERE d.client_key IS NULL

UNION ALL

SELECT 'ventes_produit', COUNT(*)
FROM dw.fact_ventes f
LEFT JOIN dw.dim_produit d
    ON f.produit_key = d.produit_key
WHERE d.produit_key IS NULL

UNION ALL

SELECT 'ventes_vendeur', COUNT(*)
FROM dw.fact_ventes f
LEFT JOIN dw.dim_vendeur d
    ON f.vendeur_key = d.vendeur_key
WHERE d.vendeur_key IS NULL

UNION ALL

SELECT 'ventes_date', COUNT(*)
FROM dw.fact_ventes f
LEFT JOIN dw.dim_date d
    ON f.date_achat_key = d.date_key
WHERE d.date_key IS NULL

UNION ALL

SELECT 'commandes_client', COUNT(*)
FROM dw.fact_commandes f
LEFT JOIN dw.dim_client d
    ON f.client_key = d.client_key
WHERE d.client_key IS NULL

UNION ALL

SELECT 'commandes_statut', COUNT(*)
FROM dw.fact_commandes f
LEFT JOIN dw.dim_statut d
    ON f.statut_key = d.statut_key
WHERE d.statut_key IS NULL

UNION ALL

SELECT 'commandes_date', COUNT(*)
FROM dw.fact_commandes f
LEFT JOIN dw.dim_date d
    ON f.date_achat_key = d.date_key
WHERE d.date_key IS NULL;


-- ==================================================
-- 5. VALIDATION DE LA COHERENCE DES DEUX FAITS
-- ==================================================

WITH ventes_agregees AS (
    SELECT
        order_id,
        SUM(quantite) AS quantite,
        SUM(prix) AS ventes,
        SUM(frais_transport) AS transport,
        SUM(montant_total) AS total
    FROM dw.fact_ventes
    GROUP BY order_id
)
SELECT
    COUNT(*) AS commandes_incoherentes
FROM dw.fact_commandes c
LEFT JOIN ventes_agregees v
    ON c.order_id = v.order_id
WHERE c.nombre_articles
          IS DISTINCT FROM COALESCE(v.quantite, 0)
   OR c.montant_ventes IS DISTINCT FROM v.ventes
   OR c.frais_transport IS DISTINCT FROM v.transport
   OR c.montant_total IS DISTINCT FROM v.total;


-- ==================================================
-- 6. VALIDATION DES DELAIS DE LIVRAISON
-- ==================================================

SELECT
    COUNT(*) AS total_commandes,

    COUNT(*) FILTER (
        WHERE delivery_days < 0
    ) AS delais_negatifs,

    COUNT(*) FILTER (
        WHERE delay_days < 0
    ) AS retards_negatifs,

    COUNT(*) FILTER (
        WHERE is_late = 1
    ) AS commandes_en_retard,

    COUNT(*) FILTER (
        WHERE date_anomaly = 1
    ) AS anomalies_dates,

    ROUND(AVG(delivery_days), 2)
        AS delai_moyen_livraison

FROM dw.fact_commandes;


-- ==================================================
-- 7. VALIDATION DES AVIS ET DE LA CIBLE ML
-- ==================================================

SELECT
    COUNT(*) AS total_commandes,

    COUNT(review_score) AS commandes_avec_avis,

    COUNT(*) FILTER (
        WHERE review_score IS NULL
    ) AS commandes_sans_avis,

    COUNT(*) FILTER (
        WHERE is_dissatisfied = 1
    ) AS clients_mecontents,

    COUNT(*) FILTER (
        WHERE is_dissatisfied = 0
    ) AS clients_non_mecontents,

    COUNT(*) FILTER (
        WHERE is_dissatisfied IS DISTINCT FROM
            CASE
                WHEN review_score IS NULL THEN NULL
                WHEN review_score <= 2 THEN 1
                ELSE 0
            END
    ) AS erreurs_cible

FROM dw.fact_commandes;


-- ==================================================
-- 8. VALIDATION DE LA POPULATION MACHINE LEARNING
-- ==================================================

SELECT
    COUNT(*) AS commandes_eligibles,

    COUNT(*) FILTER (
        WHERE f.is_dissatisfied = 1
    ) AS classe_mecontente,

    COUNT(*) FILTER (
        WHERE f.is_dissatisfied = 0
    ) AS classe_non_mecontente,

    ROUND(
        100.0 * AVG(f.is_dissatisfied), 2
    ) AS taux_mecontentement

FROM dw.fact_commandes f
JOIN dw.dim_statut s
    ON f.statut_key = s.statut_key
WHERE s.order_status = 'delivered'
  AND f.review_score IS NOT NULL;


-- ==================================================
-- 9. VALIDATION DE LA COUVERTURE GEOGRAPHIQUE
-- ==================================================

SELECT
    COUNT(*) AS total_ventes,

    COUNT(*) FILTER (
        WHERE geographie_client_key IS NULL
    ) AS ventes_sans_geographie_client,

    COUNT(*) FILTER (
        WHERE geographie_vendeur_key IS NULL
    ) AS ventes_sans_geographie_vendeur

FROM dw.fact_ventes;

SELECT
    COUNT(*) AS total_localisations,

    COUNT(*) FILTER (
        WHERE latitude IS NULL
           OR longitude IS NULL
    ) AS localisations_sans_gps

FROM dw.dim_geographie;


-- ==================================================
-- 10. TESTS AUTOMATIQUES BLOQUANTS
-- ==================================================

DO $$
BEGIN

    IF (SELECT COUNT(*) FROM dw.fact_ventes)
       <> (SELECT COUNT(*) FROM src.order_items)
    THEN
        RAISE EXCEPTION 'ECHEC : volume des ventes';
    END IF;

    IF (SELECT COUNT(*) FROM dw.fact_commandes)
       <> (SELECT COUNT(*) FROM src.orders)
    THEN
        RAISE EXCEPTION 'ECHEC : volume des commandes';
    END IF;

    IF (SELECT COUNT(*) FROM dw.dim_client)
       <> (SELECT COUNT(DISTINCT customer_unique_id)
           FROM staging.customers)
    THEN
        RAISE EXCEPTION 'ECHEC : dimension client';
    END IF;

    IF (SELECT COUNT(*) FROM dw.dim_produit)
       <> (SELECT COUNT(*) FROM staging.products)
    THEN
        RAISE EXCEPTION 'ECHEC : dimension produit';
    END IF;

    IF (SELECT COUNT(*) FROM dw.dim_vendeur)
       <> (SELECT COUNT(*) FROM staging.sellers)
    THEN
        RAISE EXCEPTION 'ECHEC : dimension vendeur';
    END IF;

    IF (SELECT SUM(prix) FROM dw.fact_ventes)
       IS DISTINCT FROM
       (SELECT SUM(price) FROM src.order_items)
    THEN
        RAISE EXCEPTION 'ECHEC : montant des ventes';
    END IF;

    IF (SELECT SUM(frais_transport) FROM dw.fact_ventes)
       IS DISTINCT FROM
       (SELECT SUM(freight_value) FROM src.order_items)
    THEN
        RAISE EXCEPTION 'ECHEC : frais de transport';
    END IF;

    IF (SELECT SUM(montant_paiement)
        FROM dw.fact_commandes)
       IS DISTINCT FROM
       (SELECT SUM(payment_value) FROM src.payments)
    THEN
        RAISE EXCEPTION 'ECHEC : montant des paiements';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM dw.fact_commandes
        WHERE delivery_days < 0
           OR delay_days < 0
    )
    THEN
        RAISE EXCEPTION 'ECHEC : delais negatifs';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM dw.fact_commandes
        WHERE is_dissatisfied IS DISTINCT FROM
            CASE
                WHEN review_score IS NULL THEN NULL
                WHEN review_score <= 2 THEN 1
                ELSE 0
            END
    )
    THEN
        RAISE EXCEPTION 'ECHEC : cible ML incorrecte';
    END IF;

    RAISE NOTICE
        'SUCCES : Tous les tests automatiques ont ete valides.';

END $$;