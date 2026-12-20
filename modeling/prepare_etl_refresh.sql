-- ==================================================
-- PROJET OLIST BI & IA
-- Preparation avant reexecution complete de l'ETL
-- ATTENTION : sauvegarder les predictions avant execution
-- ==================================================

BEGIN;

DROP VIEW IF EXISTS dw.vue_evaluation_ml;

DROP VIEW IF EXISTS dw.vue_scoring;

DROP VIEW IF EXISTS dw.vue_apprentissage;

DROP TABLE IF EXISTS dw.score_mecontentement;

COMMIT;