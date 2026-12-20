-- ==================================================
-- PROJET OLIST BI & IA
-- MACHINE LEARNING
-- Table des scores de mecontentement
-- Grain : une ligne par commande
-- ==================================================

CREATE TABLE IF NOT EXISTS dw.score_mecontentement (

    order_id VARCHAR(32) PRIMARY KEY,

    livraison_ts TIMESTAMP NOT NULL,

    score_mecontentement DOUBLE PRECISION NOT NULL
        CHECK (score_mecontentement BETWEEN 0 AND 1),

    classe_predite SMALLINT NOT NULL
        CHECK (classe_predite IN (0, 1)),

    modele VARCHAR(50) NOT NULL,

    ensemble VARCHAR(30) NOT NULL
        CHECK (ensemble IN (
            'Entrainement',
            'Test',
            'Hors evaluation'
        )),

    date_scoring TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_score_commande
        FOREIGN KEY (order_id)
        REFERENCES dw.fact_commandes(order_id)

);