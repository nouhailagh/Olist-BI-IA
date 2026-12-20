-- ==================================================
-- PROJET OLIST BI & IA
-- MACHINE LEARNING
-- Vue d'evaluation pour Power BI
-- ==================================================

CREATE OR REPLACE VIEW dw.vue_evaluation_ml AS

SELECT
    s.order_id,
    s.livraison_ts,
    s.score_mecontentement,
    s.classe_predite,
    a.mecontent AS classe_reelle,
    s.modele,
    s.ensemble,

    CASE
        WHEN s.classe_predite = 1 AND a.mecontent = 1
            THEN 'Vrai positif'
        WHEN s.classe_predite = 1 AND a.mecontent = 0
            THEN 'Faux positif'
        WHEN s.classe_predite = 0 AND a.mecontent = 1
            THEN 'Faux negatif'
        ELSE 'Vrai negatif'
    END AS resultat_prediction

FROM dw.score_mecontentement s

INNER JOIN dw.vue_apprentissage a
    ON s.order_id = a.order_id

WHERE s.ensemble = 'Test';