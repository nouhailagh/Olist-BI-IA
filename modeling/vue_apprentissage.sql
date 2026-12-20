-- ==================================================
-- PROJET OLIST BI & IA
-- MACHINE LEARNING
-- Construction du dataset d'apprentissage
-- Grain : une ligne par commande
-- ==================================================
CREATE OR REPLACE VIEW dw.vue_apprentissage AS
-- 1. Identification de la chronologie des avis

WITH premiers_avis AS (
    SELECT
        order_id,
        MIN(review_answer_timestamp) AS premier_avis,
        COUNT(*) FILTER (
            WHERE review_answer_timestamp IS NULL
        ) AS avis_sans_date,
        MAX(review_answer_timestamp) FILTER (
            WHERE review_score BETWEEN 1 AND 5
        ) AS date_disponibilite_cible
    FROM src.reviews
    GROUP BY order_id
),

-- 2. Selection des commandes admissibles

commandes_admissibles AS (
    SELECT
        f.order_id,
        f.geographie_client_key,
        f.delivery_days,
        f.montant_ventes,
        f.frais_transport,
        f.nombre_articles,
        f.review_score,
        o.order_purchase_timestamp,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date,
        a.date_disponibilite_cible
    FROM dw.fact_commandes f
    JOIN staging.orders o
        ON f.order_id = o.order_id
    JOIN premiers_avis a
        ON f.order_id = a.order_id
    WHERE o.order_status = 'delivered'
        AND o.order_delivered_customer_date IS NOT NULL
        AND o.order_purchase_timestamp IS NOT NULL
        AND o.order_estimated_delivery_date IS NOT NULL
        AND o.order_delivered_customer_date
            >= o.order_purchase_timestamp
        AND f.delivery_days >= 0
        AND f.review_score BETWEEN 1 AND 5
        AND o.date_anomaly = 0
        AND a.premier_avis > o.order_delivered_customer_date
        AND a.avis_sans_date = 0
),

-- 3. Calcul du nombre de vendeurs par commande

vendeurs_par_commande AS (
    SELECT
        order_id,
        COUNT(DISTINCT vendeur_key) AS nb_vendeurs
    FROM dw.fact_ventes
    GROUP BY order_id
),

-- 4. Classement des articles par valeur de vente

categories_classees AS (
    SELECT
        v.order_id,
        p.categorie_anglais AS categorie,
        ROW_NUMBER() OVER (
            PARTITION BY v.order_id
            ORDER BY
                v.prix * v.quantite DESC NULLS LAST,
                p.categorie_anglais ASC NULLS LAST,
                v.order_item_id ASC
        ) AS rang
    FROM dw.fact_ventes v
    LEFT JOIN dw.dim_produit p
        ON v.produit_key = p.produit_key
),

-- 5. Selection de la categorie principale

categories_principales AS (
    SELECT
        order_id,
        categorie AS categorie_principale
    FROM categories_classees
    WHERE rang = 1
),

-- 6. Comparaison geographique client-vendeurs

geographie_par_commande AS (
    SELECT
        c.order_id,

        CASE
            WHEN COUNT(*) FILTER (
                WHERE gc.etat IS NOT NULL
                    AND gv.etat IS NOT NULL
                    AND gc.etat <> gv.etat
            ) > 0
            THEN FALSE

            WHEN COUNT(*) FILTER (
                WHERE gc.etat IS NULL
                    OR gv.etat IS NULL
            ) > 0
            THEN NULL

            ELSE TRUE

        END AS meme_etat_vendeurs

    FROM commandes_admissibles c

    JOIN dw.fact_ventes v
        ON c.order_id = v.order_id

    LEFT JOIN dw.dim_geographie gc
        ON c.geographie_client_key = gc.geographie_key

    LEFT JOIN dw.dim_geographie gv
        ON v.geographie_vendeur_key = gv.geographie_key

    GROUP BY c.order_id
),

-- 7. Construction du dataset ML

dataset_ml AS (
    SELECT
        c.order_id,

        -- Metadonnees temporelles
        c.order_delivered_customer_date AS livraison_ts,
        c.date_disponibilite_cible,

        -- Variables explicatives
        c.delivery_days AS delai_livraison,

        (
            c.order_delivered_customer_date::date
            - c.order_estimated_delivery_date::date
        ) AS retard_livraison,

        c.montant_ventes AS prix_total,
        c.frais_transport AS frais_port_total,
        c.nombre_articles AS nb_articles,
        v.nb_vendeurs,
        p.categorie_principale,
        g.meme_etat_vendeurs,

        -- Variable cible
        CASE
            WHEN c.review_score IN (1, 2) THEN 1
            WHEN c.review_score IN (3, 4, 5) THEN 0
            ELSE NULL
        END AS mecontent

    FROM commandes_admissibles c

    LEFT JOIN vendeurs_par_commande v
        ON c.order_id = v.order_id

    LEFT JOIN categories_principales p
        ON c.order_id = p.order_id

    LEFT JOIN geographie_par_commande g
        ON c.order_id = g.order_id
)

-- 8. Creation de la vue d'apprentissage

SELECT *
FROM dataset_ml;