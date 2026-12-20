-- ==================================================
-- Projet : Olist BI & IA
-- Responsable : Insaf - Data Engineering
-- Fichier : creation.sql
-- Base de donnees : olist_bi
-- Objectif : Creation des structures de l'entrepot
-- ==================================================

-- 1. Creation des schemas

CREATE SCHEMA IF NOT EXISTS src;
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS dw;

-- 2. Documentation des schemas

COMMENT ON SCHEMA src IS
'Stockage des donnees brutes provenant de Kaggle';

COMMENT ON SCHEMA staging IS
'Nettoyage et transformation des donnees';

COMMENT ON SCHEMA dw IS
'Entrepot de donnees decisionnel Olist';


-- ==================================================
-- 3. CREATION DES TABLES SOURCES (SRC)
-- ==================================================

-- 3.1. Clients
CREATE TABLE IF NOT EXISTS src.customers (
    customer_id TEXT,
    customer_unique_id TEXT,
    customer_zip_code_prefix TEXT,
    customer_city TEXT,
    customer_state TEXT
);

-- 3.2. Commandes
CREATE TABLE IF NOT EXISTS src.orders (
    order_id TEXT,
    customer_id TEXT,
    order_status TEXT,
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);

-- 3.3. Articles des commandes
CREATE TABLE IF NOT EXISTS src.order_items (
    order_id TEXT,
    order_item_id INTEGER,
    product_id TEXT,
    seller_id TEXT,
    shipping_limit_date TIMESTAMP,
    price NUMERIC,
    freight_value NUMERIC
);

-- 3.4. Paiements
CREATE TABLE IF NOT EXISTS src.payments (
    order_id TEXT,
    payment_sequential INTEGER,
    payment_type TEXT,
    payment_installments INTEGER,
    payment_value NUMERIC
);

-- 3.5. Avis clients
CREATE TABLE IF NOT EXISTS src.reviews (
    review_id TEXT,
    order_id TEXT,
    review_score INTEGER,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);

-- 3.6. Produits
CREATE TABLE IF NOT EXISTS src.products (
    product_id TEXT,
    product_category_name TEXT,
    product_name_lenght INTEGER,
    product_description_lenght INTEGER,
    product_photos_qty INTEGER,
    product_weight_g NUMERIC,
    product_length_cm NUMERIC,
    product_height_cm NUMERIC,
    product_width_cm NUMERIC
);

-- 3.7. Vendeurs
CREATE TABLE IF NOT EXISTS src.sellers (
    seller_id TEXT,
    seller_zip_code_prefix TEXT,
    seller_city TEXT,
    seller_state TEXT
);

-- 3.8. Traduction des categories
CREATE TABLE IF NOT EXISTS src.category_translation (
    product_category_name TEXT,
    product_category_name_english TEXT
);

-- 3.9. Geolocalisation
CREATE TABLE IF NOT EXISTS src.geolocation (
    geolocation_zip_code_prefix TEXT,
    geolocation_lat DOUBLE PRECISION,
    geolocation_lng DOUBLE PRECISION,
    geolocation_city TEXT,
    geolocation_state TEXT
);
