-- ==================================================
-- PROJET OLIST BI & IA
-- ETAPE : NETTOYAGE ET TRANSFORMATION DES DONNEES
-- RESPONSABLE : INSAF - DATA ENGINEERING
-- SOURCE : src
-- DESTINATION : staging
-- ==================================================

CREATE SCHEMA IF NOT EXISTS staging;

-- ==================================================
-- 1. NETTOYAGE DES CLIENTS
-- ==================================================

DROP TABLE IF EXISTS staging.customers;

CREATE TABLE staging.customers AS
SELECT
    TRIM(customer_id) AS customer_id,
    TRIM(customer_unique_id) AS customer_unique_id,
    LPAD(TRIM(customer_zip_code_prefix), 5, '0')
        AS customer_zip_code_prefix,
    LOWER(TRIM(customer_city)) AS customer_city,
    UPPER(TRIM(customer_state)) AS customer_state
FROM src.customers;

ALTER TABLE staging.customers
ADD PRIMARY KEY (customer_id);

-- ==================================================
-- 2. NETTOYAGE DES VENDEURS
-- ==================================================

DROP TABLE IF EXISTS staging.sellers;

CREATE TABLE staging.sellers AS
SELECT
    TRIM(seller_id) AS seller_id,
    LPAD(TRIM(seller_zip_code_prefix), 5, '0')
        AS seller_zip_code_prefix,
    LOWER(TRIM(seller_city)) AS seller_city,
    UPPER(TRIM(seller_state)) AS seller_state
FROM src.sellers;

ALTER TABLE staging.sellers
ADD PRIMARY KEY (seller_id);


-- ==================================================
-- 3. NETTOYAGE ET TRADUCTION DES PRODUITS
-- ==================================================

DROP TABLE IF EXISTS staging.products;

CREATE TABLE staging.products AS
SELECT
    TRIM(p.product_id) AS product_id,

    COALESCE(
        NULLIF(TRIM(p.product_category_name), ''),
        'Unknown'
    ) AS product_category_name,

    COALESCE(
        NULLIF(TRIM(t.product_category_name_english), ''),
        NULLIF(TRIM(p.product_category_name), ''),
        'Unknown'
    ) AS product_category_name_english,

    p.product_name_lenght,
    p.product_description_lenght,
    p.product_photos_qty,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm

FROM src.products p
LEFT JOIN src.category_translation t
    ON p.product_category_name = t.product_category_name;

ALTER TABLE staging.products
ADD PRIMARY KEY (product_id);

-- ==================================================
-- 4. NETTOYAGE DE LA GEOLOCALISATION
-- ==================================================

DROP TABLE IF EXISTS staging.geolocation;

CREATE TABLE staging.geolocation AS
WITH geo_clean AS (
    SELECT DISTINCT
        LPAD(TRIM(geolocation_zip_code_prefix), 5, '0')
            AS geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        LOWER(TRIM(geolocation_city))
            AS geolocation_city,
        UPPER(TRIM(geolocation_state))
            AS geolocation_state
    FROM src.geolocation
    WHERE geolocation_zip_code_prefix IS NOT NULL
      AND geolocation_lat BETWEEN -90 AND 90
      AND geolocation_lng BETWEEN -180 AND 180
)
SELECT
    geolocation_zip_code_prefix,
    AVG(geolocation_lat) AS geolocation_lat,
    AVG(geolocation_lng) AS geolocation_lng,
    MODE() WITHIN GROUP (
        ORDER BY geolocation_city
    ) AS geolocation_city,
    MODE() WITHIN GROUP (
        ORDER BY geolocation_state
    ) AS geolocation_state
FROM geo_clean
GROUP BY geolocation_zip_code_prefix;

ALTER TABLE staging.geolocation
ADD PRIMARY KEY (geolocation_zip_code_prefix);

-- ==================================================
-- 5. NETTOYAGE DES COMMANDES
-- ==================================================

DROP TABLE IF EXISTS staging.orders;

CREATE TABLE staging.orders AS
SELECT
    TRIM(order_id) AS order_id,
    TRIM(customer_id) AS customer_id,
    LOWER(TRIM(order_status)) AS order_status,

    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,

    -- Delai reel de livraison en jours
    CASE
        WHEN order_delivered_customer_date
             >= order_purchase_timestamp
        THEN order_delivered_customer_date::date
             - order_purchase_timestamp::date
        ELSE NULL
    END AS delivery_days,

    -- Retard de livraison en jours
    CASE
        WHEN order_delivered_customer_date
             >= order_purchase_timestamp
         AND order_estimated_delivery_date IS NOT NULL
        THEN GREATEST(
            order_delivered_customer_date::date
            - order_estimated_delivery_date::date,
            0
        )
        ELSE NULL
    END AS delay_days,

    -- Indicateur de retard
    CASE
        WHEN order_delivered_customer_date IS NULL
          OR order_estimated_delivery_date IS NULL
          OR order_delivered_customer_date
             < order_purchase_timestamp
        THEN NULL
        WHEN order_delivered_customer_date::date
             > order_estimated_delivery_date::date
        THEN 1
        ELSE 0
    END AS is_late,

    -- Indicateur d'anomalie chronologique
    CASE
        WHEN order_approved_at
             < order_purchase_timestamp
          OR order_delivered_carrier_date
             < order_purchase_timestamp
          OR order_delivered_customer_date
             < order_purchase_timestamp
          OR order_delivered_customer_date
             < order_delivered_carrier_date
        THEN 1
        ELSE 0
    END AS date_anomaly

FROM src.orders;

ALTER TABLE staging.orders
ADD PRIMARY KEY (order_id);


-- ==================================================
-- 6. PREPARATION DES ARTICLES DE COMMANDE
-- ==================================================

DROP TABLE IF EXISTS staging.order_items;

CREATE TABLE staging.order_items AS
SELECT
    TRIM(order_id) AS order_id,
    order_item_id,
    TRIM(product_id) AS product_id,
    TRIM(seller_id) AS seller_id,
    shipping_limit_date,
    price,
    freight_value,

    -- Montant total de l'article
    price + freight_value AS total_amount,

    -- Quantite au grain article
    1 AS quantity,

    -- Indicateur d'anomalie financiere
    CASE
        WHEN price <= 0
          OR freight_value < 0
          OR price IS NULL
          OR freight_value IS NULL
        THEN 1
        ELSE 0
    END AS amount_anomaly

FROM src.order_items;

ALTER TABLE staging.order_items
ADD PRIMARY KEY (order_id, order_item_id);



-- ==================================================
-- 7. AGREGATION DES PAIEMENTS
-- ==================================================

DROP TABLE IF EXISTS staging.payments;

CREATE TABLE staging.payments AS
SELECT
    TRIM(order_id) AS order_id,

    COUNT(*) AS payment_count,

    SUM(payment_value) AS total_payment,

    MAX(payment_installments) AS max_installments,

    STRING_AGG(
        DISTINCT payment_type,
        ', ' ORDER BY payment_type
    ) AS payment_types,

    COUNT(*) FILTER (
        WHERE payment_value < 0
           OR payment_value IS NULL
    ) AS payment_anomalies

FROM src.payments
GROUP BY TRIM(order_id);

ALTER TABLE staging.payments
ADD PRIMARY KEY (order_id);


-- ==================================================
-- 8. NETTOYAGE ET DEDUPLICATION DES AVIS
-- ==================================================

DROP TABLE IF EXISTS staging.reviews;

CREATE TABLE staging.reviews AS
WITH reviews_ranked AS (
    SELECT
        TRIM(review_id) AS review_id,
        TRIM(order_id) AS order_id,
        review_score,
        review_comment_title,
        review_comment_message,
        review_creation_date,
        review_answer_timestamp,

        ROW_NUMBER() OVER (
            PARTITION BY TRIM(order_id)
            ORDER BY
                review_answer_timestamp DESC NULLS LAST,
                review_creation_date DESC NULLS LAST,
                review_id DESC,
                review_score DESC,
                review_comment_title DESC NULLS LAST,
                review_comment_message DESC NULLS LAST
        ) AS rn

    FROM src.reviews
    WHERE review_score BETWEEN 1 AND 5
      AND NULLIF(TRIM(order_id), '') IS NOT NULL
)
SELECT
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp,

    CASE
        WHEN review_score <= 2 THEN 1
        ELSE 0
    END AS is_dissatisfied

FROM reviews_ranked
WHERE rn = 1;

ALTER TABLE staging.reviews
ADD PRIMARY KEY (order_id);


-- ==================================================
-- 9. VALIDATION GLOBALE DU STAGING
-- ==================================================

SELECT 'customers' AS table_name, COUNT(*) AS total
FROM staging.customers

UNION ALL

SELECT 'sellers', COUNT(*)
FROM staging.sellers

UNION ALL

SELECT 'products', COUNT(*)
FROM staging.products

UNION ALL

SELECT 'geolocation', COUNT(*)
FROM staging.geolocation

UNION ALL

SELECT 'orders', COUNT(*)
FROM staging.orders

UNION ALL

SELECT 'order_items', COUNT(*)
FROM staging.order_items

UNION ALL

SELECT 'payments', COUNT(*)
FROM staging.payments

UNION ALL

SELECT 'reviews', COUNT(*)
FROM staging.reviews;

