-- ==================================================
-- PROJET OLIST BI & IA
-- ETAPE : CHARGEMENT DU DATA WAREHOUSE
-- RESPONSABLE : INSAF - DATA ENGINEERING
-- SOURCE : staging
-- DESTINATION : dw
-- ==================================================

BEGIN;

-- ==================================================
-- 0. INITIALISATION DU CHARGEMENT
-- ==================================================

TRUNCATE TABLE
    dw.fact_ventes,
    dw.fact_commandes,
    dw.dim_date,
    dw.dim_geographie,
    dw.dim_client,
    dw.dim_produit,
    dw.dim_vendeur,
    dw.dim_statut
RESTART IDENTITY;


-- ==================================================
-- 1. CHARGEMENT DE LA DIMENSION DATE
-- ==================================================

WITH dates_source AS (
    SELECT order_purchase_timestamp::date AS d
    FROM staging.orders

    UNION ALL

    SELECT order_delivered_customer_date::date
    FROM staging.orders

    UNION ALL

    SELECT order_estimated_delivery_date::date
    FROM staging.orders
),
bornes AS (
    SELECT MIN(d) AS date_min,
           MAX(d) AS date_max
    FROM dates_source
),
calendrier AS (
    SELECT generate_series(
        date_min::timestamp,
        date_max::timestamp,
        INTERVAL '1 day'
    )::date AS d
    FROM bornes
)
INSERT INTO dw.dim_date (
    date_key,
    date_complete,
    jour,
    mois,
    nom_mois,
    trimestre,
    annee,
    jour_semaine,
    nom_jour,
    est_weekend
)
SELECT
    TO_CHAR(d, 'YYYYMMDD')::integer,
    d,
    EXTRACT(DAY FROM d)::integer,
    EXTRACT(MONTH FROM d)::integer,

    (ARRAY[
        'Janvier', 'Fevrier', 'Mars',
        'Avril', 'Mai', 'Juin',
        'Juillet', 'Aout', 'Septembre',
        'Octobre', 'Novembre', 'Decembre'
    ])[EXTRACT(MONTH FROM d)::integer],

    EXTRACT(QUARTER FROM d)::integer,
    EXTRACT(YEAR FROM d)::integer,
    EXTRACT(ISODOW FROM d)::integer,

    (ARRAY[
        'Lundi', 'Mardi', 'Mercredi',
        'Jeudi', 'Vendredi',
        'Samedi', 'Dimanche'
    ])[EXTRACT(ISODOW FROM d)::integer],

    EXTRACT(ISODOW FROM d) IN (6, 7)

FROM calendrier
ORDER BY d;


-- ==================================================
-- 2. CHARGEMENT DE LA DIMENSION GEOGRAPHIE
-- ==================================================

WITH localisations AS (
    SELECT
        customer_zip_code_prefix AS code_postal,
        customer_city AS ville,
        customer_state AS etat
    FROM staging.customers

    UNION

    SELECT
        seller_zip_code_prefix,
        seller_city,
        seller_state
    FROM staging.sellers
)
INSERT INTO dw.dim_geographie (
    code_postal,
    ville,
    etat,
    pays,
    latitude,
    longitude
)
SELECT
    l.code_postal,
    l.ville,
    l.etat,
    'Brazil',
    g.geolocation_lat,
    g.geolocation_lng
FROM localisations l
LEFT JOIN staging.geolocation g
    ON l.code_postal = g.geolocation_zip_code_prefix
WHERE l.code_postal IS NOT NULL
  AND l.ville IS NOT NULL
  AND l.etat IS NOT NULL
ORDER BY l.code_postal, l.ville, l.etat;


-- ==================================================
-- 3. CHARGEMENT DE LA DIMENSION CLIENT
-- ==================================================

INSERT INTO dw.dim_client (
    customer_unique_id
)
SELECT DISTINCT customer_unique_id
FROM staging.customers
WHERE customer_unique_id IS NOT NULL
ORDER BY customer_unique_id;


-- ==================================================
-- 4. CHARGEMENT DE LA DIMENSION PRODUIT
-- ==================================================

INSERT INTO dw.dim_produit (
    product_id,
    categorie_portugais,
    categorie_anglais,
    longueur_nom,
    longueur_description,
    nombre_photos,
    poids_g,
    longueur_cm,
    hauteur_cm,
    largeur_cm
)
SELECT
    product_id,
    product_category_name,
    product_category_name_english,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM staging.products
ORDER BY product_id;


-- ==================================================
-- 5. CHARGEMENT DE LA DIMENSION VENDEUR
-- ==================================================

INSERT INTO dw.dim_vendeur (
    seller_id
)
SELECT seller_id
FROM staging.sellers
ORDER BY seller_id;


-- ==================================================
-- 6. CHARGEMENT DE LA DIMENSION STATUT
-- ==================================================

INSERT INTO dw.dim_statut (
    order_status,
    libelle_statut
)
SELECT DISTINCT
    order_status,

    CASE order_status
        WHEN 'delivered' THEN 'Livree'
        WHEN 'shipped' THEN 'Expediee'
        WHEN 'canceled' THEN 'Annulee'
        WHEN 'unavailable' THEN 'Indisponible'
        WHEN 'invoiced' THEN 'Facturee'
        WHEN 'processing' THEN 'En traitement'
        WHEN 'created' THEN 'Creee'
        WHEN 'approved' THEN 'Approuvee'
        ELSE 'Inconnu'
    END

FROM staging.orders
ORDER BY order_status;


-- ==================================================
-- 7. CHARGEMENT DE FACT_VENTES
-- ==================================================

INSERT INTO dw.fact_ventes (
    order_id,
    order_item_id,
    date_achat_key,
    client_key,
    produit_key,
    vendeur_key,
    geographie_client_key,
    geographie_vendeur_key,
    statut_key,
    quantite,
    prix,
    frais_transport,
    montant_total,
    amount_anomaly
)
SELECT
    i.order_id,
    i.order_item_id,
    d.date_key,
    dc.client_key,
    dp.produit_key,
    dv.vendeur_key,
    gc.geographie_key,
    gv.geographie_key,
    ds.statut_key,
    i.quantity,
    i.price,
    i.freight_value,
    i.total_amount,
    i.amount_anomaly

FROM staging.order_items i

LEFT JOIN staging.orders o
    ON i.order_id = o.order_id

LEFT JOIN staging.customers c
    ON o.customer_id = c.customer_id

LEFT JOIN staging.sellers s
    ON i.seller_id = s.seller_id

LEFT JOIN dw.dim_date d
    ON o.order_purchase_timestamp::date = d.date_complete

LEFT JOIN dw.dim_client dc
    ON c.customer_unique_id = dc.customer_unique_id

LEFT JOIN dw.dim_produit dp
    ON i.product_id = dp.product_id

LEFT JOIN dw.dim_vendeur dv
    ON i.seller_id = dv.seller_id

LEFT JOIN dw.dim_geographie gc
    ON c.customer_zip_code_prefix = gc.code_postal
   AND c.customer_city = gc.ville
   AND c.customer_state = gc.etat

LEFT JOIN dw.dim_geographie gv
    ON s.seller_zip_code_prefix = gv.code_postal
   AND s.seller_city = gv.ville
   AND s.seller_state = gv.etat

LEFT JOIN dw.dim_statut ds
    ON o.order_status = ds.order_status;


-- ==================================================
-- 8. CHARGEMENT DE FACT_COMMANDES
-- ==================================================

WITH articles_agreges AS (
    SELECT
        order_id,
        SUM(quantity) AS nombre_articles,
        SUM(price) AS montant_ventes,
        SUM(freight_value) AS frais_transport,
        SUM(total_amount) AS montant_total
    FROM staging.order_items
    GROUP BY order_id
)
INSERT INTO dw.fact_commandes (
    order_id,
    date_achat_key,
    date_livraison_key,
    date_livraison_estimee_key,
    client_key,
    geographie_client_key,
    statut_key,
    nombre_articles,
    montant_ventes,
    frais_transport,
    montant_total,
    montant_paiement,
    nombre_paiements,
    max_installments,
    payment_types,
    delivery_days,
    delay_days,
    is_late,
    date_anomaly,
    review_score,
    is_dissatisfied
)
SELECT
    o.order_id,
    da.date_key,
    dl.date_key,
    de.date_key,
    dc.client_key,
    gc.geographie_key,
    ds.statut_key,

    COALESCE(a.nombre_articles, 0),
    a.montant_ventes,
    a.frais_transport,
    a.montant_total,

    p.total_payment,
    p.payment_count,
    p.max_installments,
    p.payment_types,

    o.delivery_days,
    o.delay_days,
    o.is_late,
    o.date_anomaly,

    r.review_score,
    r.is_dissatisfied

FROM staging.orders o

LEFT JOIN staging.customers c
    ON o.customer_id = c.customer_id

LEFT JOIN dw.dim_client dc
    ON c.customer_unique_id = dc.customer_unique_id

LEFT JOIN dw.dim_geographie gc
    ON c.customer_zip_code_prefix = gc.code_postal
   AND c.customer_city = gc.ville
   AND c.customer_state = gc.etat

LEFT JOIN dw.dim_date da
    ON o.order_purchase_timestamp::date = da.date_complete

LEFT JOIN dw.dim_date dl
    ON o.order_delivered_customer_date::date = dl.date_complete

LEFT JOIN dw.dim_date de
    ON o.order_estimated_delivery_date::date = de.date_complete

LEFT JOIN dw.dim_statut ds
    ON o.order_status = ds.order_status

LEFT JOIN articles_agreges a
    ON o.order_id = a.order_id

LEFT JOIN staging.payments p
    ON o.order_id = p.order_id

LEFT JOIN staging.reviews r
    ON o.order_id = r.order_id;


-- ==================================================
-- 9. CONTROLES AVANT VALIDATION
-- ==================================================

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM dw.fact_ventes)
       <> (SELECT COUNT(*) FROM staging.order_items)
    THEN
        RAISE EXCEPTION 'Nombre de ventes incorrect';
    END IF;

    IF (SELECT COUNT(*) FROM dw.fact_commandes)
       <> (SELECT COUNT(*) FROM staging.orders)
    THEN
        RAISE EXCEPTION 'Nombre de commandes incorrect';
    END IF;

    IF (SELECT SUM(prix) FROM dw.fact_ventes)
       IS DISTINCT FROM
       (SELECT SUM(price) FROM staging.order_items)
    THEN
        RAISE EXCEPTION 'Montant des ventes incorrect';
    END IF;

    IF (SELECT SUM(frais_transport) FROM dw.fact_ventes)
       IS DISTINCT FROM
       (SELECT SUM(freight_value) FROM staging.order_items)
    THEN
        RAISE EXCEPTION 'Montant du transport incorrect';
    END IF;

    IF (SELECT SUM(montant_paiement) FROM dw.fact_commandes)
       IS DISTINCT FROM
       (SELECT SUM(total_payment) FROM staging.payments)
    THEN
        RAISE EXCEPTION 'Montant des paiements incorrect';
    END IF;
END $$;

COMMIT;