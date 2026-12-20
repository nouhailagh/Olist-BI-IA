
-- ==================================================
-- Projet : Olist BI & IA
-- Responsable : Insaf - Data Engineering
-- Fichier : qualite.sql
-- Objectif : Diagnostic de la qualite des donnees SRC
-- ==================================================


-- ==================================================
-- 1. CONTROLE DES VOLUMES
-- ==================================================

SELECT 'customers' AS table_name, COUNT(*) AS total
FROM src.customers
UNION ALL
SELECT 'orders', COUNT(*) FROM src.orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM src.order_items
UNION ALL
SELECT 'payments', COUNT(*) FROM src.payments
UNION ALL
SELECT 'reviews', COUNT(*) FROM src.reviews
UNION ALL
SELECT 'products', COUNT(*) FROM src.products
UNION ALL
SELECT 'sellers', COUNT(*) FROM src.sellers
UNION ALL
SELECT 'category_translation', COUNT(*)
FROM src.category_translation
UNION ALL
SELECT 'geolocation', COUNT(*) FROM src.geolocation;


-- ==================================================
-- 2. CONTROLE DES DOUBLONS
-- ==================================================

-- Commandes
SELECT order_id, COUNT(*) AS occurrences
FROM src.orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Clients
SELECT customer_id, COUNT(*) AS occurrences
FROM src.customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Articles : cle composee
SELECT order_id, order_item_id, COUNT(*) AS occurrences
FROM src.order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

-- Produits
SELECT product_id, COUNT(*) AS occurrences
FROM src.products
GROUP BY product_id
HAVING COUNT(*) > 1;

-- Vendeurs
SELECT seller_id, COUNT(*) AS occurrences
FROM src.sellers
GROUP BY seller_id
HAVING COUNT(*) > 1;

-- Paiements
SELECT order_id, payment_sequential,
       COUNT(*) AS occurrences
FROM src.payments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;


-- ==================================================
-- 3. CONTROLE DES VALEURS MANQUANTES
-- ==================================================

SELECT
    COUNT(*) AS total_commandes,
    COUNT(*) FILTER (
        WHERE order_approved_at IS NULL
    ) AS approbation_manquante,
    COUNT(*) FILTER (
        WHERE order_delivered_carrier_date IS NULL
    ) AS expedition_manquante,
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date IS NULL
    ) AS livraison_manquante,
    COUNT(*) FILTER (
        WHERE order_status = 'delivered'
        AND order_delivered_customer_date IS NULL
    ) AS livrees_sans_date
FROM src.orders;


SELECT
    COUNT(*) AS total_produits,
    COUNT(*) FILTER (
        WHERE product_category_name IS NULL
    ) AS categorie_manquante,
    COUNT(*) FILTER (
        WHERE product_weight_g IS NULL
    ) AS poids_manquant,
    COUNT(*) FILTER (
        WHERE product_length_cm IS NULL
    ) AS longueur_manquante,
    COUNT(*) FILTER (
        WHERE product_height_cm IS NULL
    ) AS hauteur_manquante,
    COUNT(*) FILTER (
        WHERE product_width_cm IS NULL
    ) AS largeur_manquante
FROM src.products;


-- ==================================================
-- 4. INTEGRITE REFERENTIELLE
-- ==================================================

-- Commandes sans client
SELECT COUNT(*) AS commandes_sans_client
FROM src.orders o
LEFT JOIN src.customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Articles sans commande
SELECT COUNT(*) AS articles_sans_commande
FROM src.order_items i
LEFT JOIN src.orders o
    ON i.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Articles sans produit
SELECT COUNT(*) AS articles_sans_produit
FROM src.order_items i
LEFT JOIN src.products p
    ON i.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Articles sans vendeur
SELECT COUNT(*) AS articles_sans_vendeur
FROM src.order_items i
LEFT JOIN src.sellers s
    ON i.seller_id = s.seller_id
WHERE s.seller_id IS NULL;

-- Paiements sans commande
SELECT COUNT(*) AS paiements_sans_commande
FROM src.payments p
LEFT JOIN src.orders o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Avis sans commande
SELECT COUNT(*) AS avis_sans_commande
FROM src.reviews r
LEFT JOIN src.orders o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;


-- ==================================================
-- 5. COHERENCE DES DATES
-- ==================================================

SELECT
    COUNT(*) FILTER (
        WHERE order_approved_at
            < order_purchase_timestamp
    ) AS approbation_avant_achat,

    COUNT(*) FILTER (
        WHERE order_delivered_carrier_date
            < order_purchase_timestamp
    ) AS expedition_avant_achat,

    COUNT(*) FILTER (
        WHERE order_delivered_customer_date
            < order_purchase_timestamp
    ) AS livraison_avant_achat,

    COUNT(*) FILTER (
        WHERE order_delivered_customer_date
            < order_delivered_carrier_date
    ) AS livraison_avant_expedition

FROM src.orders;


-- ==================================================
-- 6. QUALITE DES AVIS CLIENTS
-- ==================================================

-- Nombre de commandes avec plusieurs avis
SELECT COUNT(*) AS commandes_avis_multiples
FROM (
    SELECT order_id
    FROM src.reviews
    GROUP BY order_id
    HAVING COUNT(*) > 1
) AS anomalies;

-- Notes invalides
SELECT COUNT(*) AS notes_invalides
FROM src.reviews
WHERE review_score NOT BETWEEN 1 AND 5
   OR review_score IS NULL;

-- Distribution des notes
SELECT review_score, COUNT(*) AS total
FROM src.reviews
GROUP BY review_score
ORDER BY review_score;


-- ==================================================
-- 7. CONTROLE DES MONTANTS FINANCIERS
-- ==================================================

SELECT
    COUNT(*) FILTER (
        WHERE price < 0 OR price IS NULL
    ) AS prix_invalides,
    COUNT(*) FILTER (
        WHERE freight_value < 0
           OR freight_value IS NULL
    ) AS frais_invalides
FROM src.order_items;

SELECT COUNT(*) AS paiements_invalides
FROM src.payments
WHERE payment_value < 0
   OR payment_value IS NULL;

-- Montants bruts avant filtrage metier
SELECT
    SUM(price) AS montant_articles,
    SUM(freight_value) AS montant_transport,
    SUM(price + freight_value) AS montant_total
FROM src.order_items;

-- Comparaison paiements et articles + transport
WITH articles AS (
    SELECT
        order_id,
        SUM(price + freight_value) AS total_articles
    FROM src.order_items
    GROUP BY order_id
),
paiements AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_paiements
    FROM src.payments
    GROUP BY order_id
)
SELECT
    COUNT(*) FILTER (
        WHERE a.total_articles IS NOT NULL
          AND p.total_paiements IS NOT NULL
          AND ABS(a.total_articles -
                  p.total_paiements) > 0.01
    ) AS ecarts_paiement,

    COUNT(*) FILTER (
        WHERE a.total_articles IS NULL
           OR p.total_paiements IS NULL
    ) AS commandes_non_comparables

FROM src.orders o
LEFT JOIN articles a ON o.order_id = a.order_id
LEFT JOIN paiements p ON o.order_id = p.order_id;


-- ==================================================
-- 8. CONTROLE DES CATEGORIES
-- ==================================================

SELECT DISTINCT p.product_category_name
FROM src.products p
LEFT JOIN src.category_translation t
    ON p.product_category_name =
       t.product_category_name
WHERE t.product_category_name IS NULL
  AND p.product_category_name IS NOT NULL
ORDER BY p.product_category_name;


-- ==================================================
-- 9. CONTROLE DE LA GEOLOCALISATION
-- ==================================================

-- Doublons exacts
SELECT
    COUNT(*) AS total_lignes,
    COUNT(DISTINCT ROW(
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state
    )) AS lignes_distinctes,

    COUNT(*) - COUNT(DISTINCT ROW(
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state
    )) AS doublons_exacts

FROM src.geolocation;


-- ==================================================
-- 10. INDICATEURS DE REFERENCE
-- ==================================================

SELECT COUNT(*) AS total_commandes
FROM src.orders;

SELECT COUNT(*) AS total_articles
FROM src.order_items;

SELECT COUNT(DISTINCT customer_unique_id)
       AS clients_uniques
FROM src.customers;

SELECT COUNT(DISTINCT seller_id)
       AS vendeurs_uniques
FROM src.sellers;

SELECT order_status, COUNT(*) AS total
FROM src.orders
GROUP BY order_status
ORDER BY total DESC;
