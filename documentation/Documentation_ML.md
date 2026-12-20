# Documentation Machine Learning — Olist BI & IA

**Responsable : Nouhaila Ghoulam**

## 1. Objectif métier

Prédire le risque de mécontentement d'un client dès la livraison de sa commande, avant la réception de son avis, afin de permettre une intervention préventive.

## 2. Méthodologie

- Classification binaire supervisée.
- Classe 0 : avis de 3 à 5 étoiles.
- Classe 1 : avis de 1 à 2 étoiles.
- Séparation chronologique des données.
- Prévention des fuites de données.
- Optimisation des hyperparamètres sur une validation temporelle.
- Évaluation finale sur un jeu de test indépendant.

## 3. Données d'apprentissage

| Indicateur | Nombre |
|---|---:|
| Commandes admissibles | 90 872 |
| Entraînement final | 71 865 |
| Test | 18 175 |
| Commandes exclues du découpage temporel | 832 |
| Variables explicatives | 8 |

## 4. Variables explicatives

- delai_livraison
- retard_livraison
- prix_total
- frais_port_total
- nb_articles
- nb_vendeurs
- categorie_principale
- meme_etat_vendeurs

## 5. Comparaison finale des modèles

Résultats obtenus sur le jeu de test.

| Métrique | Decision Tree | Random Forest |
|---|---:|---:|
| Accuracy | 83,90 % | 81,89 % |
| Precision | 20,91 % | 19,10 % |
| Recall | 31,47 % | 34,29 % |
| F1-score | 25,13 % | 24,54 % |
| ROC-AUC | 0,6251 | 0,6367 |
| Average Precision | 0,1781 | 0,1893 |

## 6. Modèle retenu

Le Decision Tree a été sélectionné selon son F1-score sur la validation temporelle et son interprétabilité.

Hyperparamètres retenus :

- criterion : entropy
- max_depth : 5
- min_samples_split : 50
- min_samples_leaf : 50
- class_weight : balanced
- random_state : 42

## 7. Matrice de confusion finale

| | Prédit 0 | Prédit 1 |
|---|---:|---:|
| Réel 0 | 14 758 | 1 857 |
| Réel 1 | 1 069 | 491 |

## 8. Résultats du scoring

| Indicateur | Résultat |
|---|---:|
| Commandes analysées | 96 282 |
| Commandes avec alerte | 22 343 |
| Commandes sans alerte | 73 939 |
| Taux global d'alertes | 23,21 % |

## 9. Intégration PostgreSQL et Power BI

Objets créés dans le schéma dw :

- vue_apprentissage : données d'apprentissage.
- vue_scoring : variables nécessaires aux prédictions.
- score_mecontentement : table des prédictions.
- vue_evaluation_ml : résultats du jeu de test.

La relation avec fact_commandes repose sur order_id.

Pour Power BI, utiliser score_mecontentement pour l'analyse des alertes et vue_evaluation_ml pour les indicateurs de performance du modèle.

## 10. Reproductibilité

Ordre d'exécution après le chargement initial du Data Warehouse :

1. modeling/vue_apprentissage.sql
2. notebooks/01_preprocessing_ml.ipynb
3. notebooks/02_decision_tree.ipynb
4. notebooks/03_random_forest.ipynb
5. notebooks/04_evaluation_finale.ipynb

Les modèles et datasets intermédiaires sont générés localement dans data/processed et ne sont pas versionnés sur GitHub.

## 11. Réactualisation du pipeline ETL

Le pipeline Data Engineering utilise DROP TABLE et TRUNCATE.

Les objets ML introduisent des dépendances qui nécessitent une procédure spécifique avant toute réexécution complète de l'ETL.

Une sauvegarde préalable des prédictions est nécessaire. Les objets ML doivent ensuite être retirés dans l'ordre de leurs dépendances, puis reconstruits après le chargement du Data Warehouse.

Cette procédure complète de réactualisation reste à tester.

## 12. Limites

- Déséquilibre important des classes.
- Performances prédictives modestes.
- Scores de risque non calibrés.
- Présence de fausses alertes.
- Taux élevé d'alertes hors évaluation (78,64 %), nécessitant une analyse spécifique.
- Données historiques et non temps réel.
- Le modèle constitue un outil d'aide à la décision et non une décision automatique.

## 13. Conclusion

La solution Machine Learning permet de générer des scores de risque de mécontentement et de les intégrer au Data Warehouse PostgreSQL.

Les résultats sont disponibles pour une exploitation dans Power BI, avec une séparation entre le scoring global et l'évaluation indépendante du modèle.