-- ==================================================
-- PROJET OLIST BI & IA
-- ETAPE : CREATION DU DATA WAREHOUSE
-- SOURCE : staging
-- DESTINATION : dw
-- ==================================================

CREATE SCHEMA IF NOT EXISTS dw;

-- ==================================================
-- 1. CREATION DE LA DIMENSION DATE
-- ==================================================

CREATE TABLE IF NOT EXISTS dw.dim_date (
    date_key INTEGER PRIMARY KEY,
    date_complete DATE NOT NULL UNIQUE,
    jour INTEGER NOT NULL,
    mois INTEGER NOT NULL,
    nom_mois VARCHAR(20) NOT NULL,
    trimestre INTEGER NOT NULL,
    annee INTEGER NOT NULL,
    jour_semaine INTEGER NOT NULL,
    nom_jour VARCHAR(20) NOT NULL,
    est_weekend BOOLEAN NOT NULL
);

-- ==================================================
-- 2. CREATION DE LA DIMENSION GEOGRAPHIE
-- ==================================================

CREATE TABLE IF NOT EXISTS dw.dim_geographie (
    geographie_key INTEGER GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    code_postal VARCHAR(5) NOT NULL,
    ville VARCHAR(150) NOT NULL,
    etat VARCHAR(2) NOT NULL,
    pays VARCHAR(50) NOT NULL DEFAULT 'Brazil',

    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,

    UNIQUE (code_postal, ville, etat)
);
-- ==================================================
-- 3. CREATION DE LA DIMENSION CLIENT
-- ==================================================

CREATE TABLE IF NOT EXISTS dw.dim_client (
    client_key INTEGER GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    customer_unique_id VARCHAR(32) NOT NULL UNIQUE
);

-- ==================================================
-- 4. CREATION DE LA DIMENSION PRODUIT
-- ==================================================

CREATE TABLE IF NOT EXISTS dw.dim_produit (
    produit_key INTEGER GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    product_id VARCHAR(32) NOT NULL UNIQUE,

    categorie_portugais VARCHAR(150) NOT NULL,
    categorie_anglais VARCHAR(150) NOT NULL,

    longueur_nom INTEGER,
    longueur_description INTEGER,
    nombre_photos INTEGER,

    poids_g NUMERIC,
    longueur_cm NUMERIC,
    hauteur_cm NUMERIC,
    largeur_cm NUMERIC
);

-- ==================================================
-- 5. CREATION DE LA DIMENSION VENDEUR
-- ==================================================

CREATE TABLE IF NOT EXISTS dw.dim_vendeur (
    vendeur_key INTEGER GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    seller_id VARCHAR(32) NOT NULL UNIQUE
);


-- ==================================================
-- 6. CREATION DE LA DIMENSION STATUT
-- ==================================================

CREATE TABLE IF NOT EXISTS dw.dim_statut (
    statut_key INTEGER GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    order_status VARCHAR(30) NOT NULL UNIQUE,
    libelle_statut VARCHAR(50) NOT NULL
);


-- ==================================================
-- 7. CREATION DE LA TABLE DE FAITS VENTES
-- Grain : un article de commande
-- ==================================================

CREATE TABLE IF NOT EXISTS dw.fact_ventes (
    vente_key BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    order_id VARCHAR(32) NOT NULL,
    order_item_id INTEGER NOT NULL,

    date_achat_key INTEGER NOT NULL
        REFERENCES dw.dim_date(date_key),

    client_key INTEGER NOT NULL
        REFERENCES dw.dim_client(client_key),

    produit_key INTEGER NOT NULL
        REFERENCES dw.dim_produit(produit_key),

    vendeur_key INTEGER NOT NULL
        REFERENCES dw.dim_vendeur(vendeur_key),

    geographie_client_key INTEGER
        REFERENCES dw.dim_geographie(geographie_key),

    geographie_vendeur_key INTEGER
        REFERENCES dw.dim_geographie(geographie_key),

    statut_key INTEGER NOT NULL
        REFERENCES dw.dim_statut(statut_key),

    quantite INTEGER NOT NULL,
    prix NUMERIC(15,2),
    frais_transport NUMERIC(15,2),
    montant_total NUMERIC(15,2),
    amount_anomaly INTEGER NOT NULL,

    UNIQUE (order_id, order_item_id)
);


-- ==================================================
-- 8. CREATION DE LA TABLE DE FAITS COMMANDES
-- Grain : une commande
-- ==================================================

CREATE TABLE IF NOT EXISTS dw.fact_commandes (
    commande_key BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    order_id VARCHAR(32) NOT NULL UNIQUE,

    date_achat_key INTEGER NOT NULL
        REFERENCES dw.dim_date(date_key),

    date_livraison_key INTEGER
        REFERENCES dw.dim_date(date_key),

    date_livraison_estimee_key INTEGER
        REFERENCES dw.dim_date(date_key),

    client_key INTEGER NOT NULL
        REFERENCES dw.dim_client(client_key),

    geographie_client_key INTEGER
        REFERENCES dw.dim_geographie(geographie_key),

    statut_key INTEGER NOT NULL
        REFERENCES dw.dim_statut(statut_key),

    nombre_articles INTEGER NOT NULL,
    montant_ventes NUMERIC(15,2),
    frais_transport NUMERIC(15,2),
    montant_total NUMERIC(15,2),

    montant_paiement NUMERIC(15,2),
    nombre_paiements INTEGER,
    max_installments INTEGER,
    payment_types TEXT,

    delivery_days INTEGER,
    delay_days INTEGER,
    is_late INTEGER CHECK (is_late IN (0, 1)),
    date_anomaly INTEGER NOT NULL,

    review_score INTEGER
        CHECK (review_score BETWEEN 1 AND 5),

    is_dissatisfied INTEGER
        CHECK (is_dissatisfied IN (0, 1))
);


-- ==================================================
-- 9. CREATION DES INDEX
-- ==================================================

CREATE INDEX IF NOT EXISTS idx_ventes_date
ON dw.fact_ventes(date_achat_key);

CREATE INDEX IF NOT EXISTS idx_ventes_produit
ON dw.fact_ventes(produit_key);

CREATE INDEX IF NOT EXISTS idx_ventes_vendeur
ON dw.fact_ventes(vendeur_key);

CREATE INDEX IF NOT EXISTS idx_ventes_client
ON dw.fact_ventes(client_key);

CREATE INDEX IF NOT EXISTS idx_commandes_date
ON dw.fact_commandes(date_achat_key);

CREATE INDEX IF NOT EXISTS idx_commandes_client
ON dw.fact_commandes(client_key);

CREATE INDEX IF NOT EXISTS idx_commandes_statut
ON dw.fact_commandes(statut_key);

CREATE INDEX IF NOT EXISTS idx_commandes_livraison
ON dw.fact_commandes(date_livraison_key);