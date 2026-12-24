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

## 11. Réactualisation du pipeline ETL et automatisation ML

### 11.1. Automatisation du scoring

Le script `scripts/run_ml_pipeline.py` permet d'automatiser :

- Le chargement du modèle Decision Tree sauvegardé.
- La reconstruction des vues SQL nécessaires au Machine Learning.
- La génération des scores de mécontentement.
- L'enregistrement des prédictions dans PostgreSQL.
- La reconstruction de la vue d'évaluation destinée à Power BI.


Commande d'exécution sur la base de test :

```powershell
python scripts/run_ml_pipeline.py --db olist_bi_test
```

Commande d'exécution sur la base principale, après validation :

```powershell
python scripts/run_ml_pipeline.py --db olist_bi --confirm-production
```

**Prérequis d'exécution :**

- Un environnement Python avec les dépendances de `requirements.txt`.
- Un fichier `.env` contenant les paramètres de connexion PostgreSQL.
- Un Data Warehouse préalablement chargé.
- Les fichiers suivants dans le dossier `data/processed/` :
  - `dataset_ml.joblib`
  - `decision_tree_final.joblib`

Ces fichiers sont générés lors de l'exécution des notebooks de prétraitement et d'entraînement ML. Ils ne sont pas versionnés sur GitHub et doivent être disponibles localement avant le lancement du pipeline de scoring.


### 11.2. Procédure de réactualisation

1. Sauvegarder la base PostgreSQL et les prédictions existantes.
2. Exécuter `modeling/prepare_etl_refresh.sql` pour retirer les dépendances ML.
3. Réexécuter le chargement du Data Warehouse.
4. Exécuter le pipeline ML pour reconstruire les objets et les prédictions.
5. Vérifier les résultats.
6. Actualiser les données dans Power BI.

### 11.3. Test d'intégration

Un test d'intégration a été réalisé avec succès sur la base isolée `olist_bi_test`, restaurée à partir d'une sauvegarde complète de `olist_bi`.

Le chargement ETL a été réexécuté en 59,44 secondes, suivi de la reconstruction automatique des prédictions ML.

| Indicateur | Avant ETL | Après ETL |
|---|---:|---:|
| Nombre de prédictions | 96 282 | 96 282 |
| Commandes avec alerte | 22 343 | 22 343 |
| Commandes sans alerte | 73 939 | 73 939 |
| Commandes de test | 18 175 | 18 175 |
| Taux d'alertes | 23,21 % | 23,21 % |
| Vrais positifs | 491 | 491 |
| Vrais négatifs | 14 758 | 14 758 |
| Faux positifs | 1 857 | 1 857 |
| Faux négatifs | 1 069 | 1 069 |

Les résultats agrégés sont identiques avant et après le rechargement ETL.


### 11.4. Périmètre et limites de validation

Le test d'intégration confirme la compatibilité entre le rechargement du Data Warehouse et le pipeline de scoring ML avec le modèle sauvegardé.

La validation complémentaire du 23 décembre 2026 confirme également la reproductibilité individuelle des prédictions lors de la réexécution du pipeline ML sur la base existante `olist_bi_test`.

La réimportation complète des données Kaggle, la reproductibilité du réentraînement des modèles et la validation globale du pipeline ETL + ML + BI restent à effectuer.

La comparaison individuelle des prédictions après une reconstruction complète du Data Warehouse reste également à valider.

Aucun script Data Engineering n'a été modifié lors de ces validations.


### 11.5. Validation de reproductibilité ML — 23 décembre 2026

#### Objectif

Vérifier que la réexécution du pipeline de scoring avec le modèle Decision Tree sauvegardé reproduit les prédictions existantes et les performances documentées.

#### Environnement de validation

- Base PostgreSQL isolée : `olist_bi_test`.
- Python : 3.14.7.
- Scikit-learn : 1.10.0.
- Pandas : 3.1.2.
- NumPy : 2.5.5.
- Joblib : 1.6.0.
- Modèle utilisé : `decision_tree_final.joblib`.

La compatibilité des dépendances et du modèle sauvegardé a été vérifiée avant l'exécution.

#### Méthodologie

1. Vérification de la connexion PostgreSQL et des volumes.
2. Vérification de la compatibilité du modèle sauvegardé.
3. Export des prédictions existantes.
4. Réexécution du pipeline ML sur la base de test.
5. Export des nouvelles prédictions.
6. Comparaison individuelle par `order_id`.
7. Exécution des contrôles SQL d'intégrité.
8. Recalcul des métriques avec Scikit-learn à partir des classes réelles, des classes prédites et des scores enregistrés dans PostgreSQL.

#### Résultats de reproductibilité

| Indicateur | Avant | Après |
|---|---:|---:|
| Nombre de prédictions | 96 282 | 96 282 |
| Commandes avec alerte | 22 343 | 22 343 |
| Commandes sans alerte | 73 939 | 73 939 |
| Commandes de test | 18 175 | 18 175 |
| Taux d'alertes | 23,21 % | 23,21 % |

#### Comparaison individuelle

| Contrôle | Nombre d'écarts |
|---|---:|
| Commandes disparues | 0 |
| Nouvelles commandes | 0 |
| Date de livraison | 0 |
| Score de mécontentement | 0 |
| Classe prédite | 0 |
| Modèle | 0 |
| Ensemble d'appartenance | 0 |

Les 96 282 prédictions sont identiques sur les champs comparés.

La date technique de génération des scores (`date_scoring`) est exclue de la comparaison, car elle peut évoluer à chaque exécution.

#### Contrôles SQL finaux

| Contrôle | Résultat | Statut |
|---|---:|---|
| Nombre de prédictions | 96 282 | OK |
| Doublons order_id | 0 | OK |
| Scores invalides | 0 | OK |
| Classes invalides | 0 | OK |
| Prédictions orphelines | 0 | OK |
| Commandes éligibles sans prédiction | 0 | OK |
| Prédictions hors population scoring | 0 | OK |
| Observations d'évaluation | 18 175 | OK |

Bilan : 8 contrôles SQL sur 8 réussis.

#### Recalcul indépendant des performances

La matrice de confusion a été recalculée avec Scikit-learn, directement à partir des classes réelles et prédites, sans utiliser les catégories de résultats de la vue SQL ni imposer les valeurs historiques.

| | Prédit 0 | Prédit 1 |
|---|---:|---:|
| Réel 0 | 14 758 | 1 857 |
| Réel 1 | 1 069 | 491 |

| Métrique | Référence | Recalcul |
|---|---:|---:|
| Accuracy | 83,90 % | 83,90 % |
| Precision | 20,91 % | 20,91 % |
| Recall | 31,47 % | 31,47 % |
| F1-score | 25,13 % | 25,13 % |
| ROC-AUC | 0,6251 | 0,6251 |
| Average Precision | 0,1781 | 0,1781 |

Les résultats SQL et Scikit-learn sont cohérents avec les performances documentées, à la précision affichée.

#### Interprétation métier

Le jeu de test contient 16 615 commandes non mécontentes et 1 560 commandes mécontentes.

Le déséquilibre des classes explique pourquoi l'accuracy ne suffit pas pour évaluer le modèle.

Un classificateur prédisant systématiquement la classe majoritaire obtiendrait une accuracy de 91,42 %, mais un rappel nul pour la classe mécontente.

Le Decision Tree détecte 491 commandes réellement associées à un mécontentement, avec un rappel de 31,47 %.

Les performances restent modestes et les alertes nécessitent une validation humaine.

#### Conclusion de la validation

La reproductibilité du pipeline de scoring ML avec le modèle sauvegardé est validée sur la base locale existante.

La base principale `olist_bi` n'a pas été modifiée lors de cette validation.

Cette validation ne constitue ni un nouveau réentraînement du modèle, ni une évaluation sur de nouvelles données, ni une reconstruction complète depuis Kaggle.

La validation collective du pipeline ETL + ML + BI reste à effectuer.


## 11 bis. Validation ML après reconstruction du Data Warehouse

### Contexte

Validation réalisée le 24 décembre 2026 sur le Data Warehouse reconstruit depuis Kaggle par le pôle Data Engineering.

- Base de travail : `olist_bi_rebuild_test`.
- PostgreSQL 18.7, port 5433.
- Base principale `olist_bi` non modifiée.
- Contrôles automatiques du Data Warehouse validés.

### Reproductibilité du preprocessing

Le notebook `01_preprocessing_ml.ipynb` a été adapté pour autoriser la base de reconstruction et vérifier la base et le port de connexion.

Les anciens artefacts ML ont été sauvegardés avant réexécution.

| Indicateur | Résultat |
|---|---:|
| Commandes admissibles à l'apprentissage | 90 872 |
| Entraînement | 71 865 |
| Test | 18 175 |
| Commandes exclues du split | 832 |
| Variables explicatives | 8 |

Date de séparation temporelle : `2018-06-09 18:11:08`.

Les huit composants du fichier `dataset_ml.joblib` ont été comparés exactement avec la référence historique. Aucune différence n'a été détectée.

### Reproductibilité du réentraînement

Les notebooks `02_decision_tree.ipynb` et `03_random_forest.ipynb` ont été réexécutés.

Les hyperparamètres, les classes prédites et les probabilités sur le jeu de test correspondent aux modèles historiques.

| Métrique | Decision Tree | Random Forest |
|---|---:|---:|
| Accuracy | 83,90 % | 81,89 % |
| Precision | 20,91 % | 19,10 % |
| Recall | 31,47 % | 34,29 % |
| F1-score | 25,13 % | 24,54 % |
| ROC-AUC | 0,6251 | 0,6367 |
| Average Precision | 0,1781 | 0,1893 |

Le Decision Tree reste le modèle final retenu.

### Intégration PostgreSQL

Le script `scripts/run_ml_pipeline.py` a été adapté pour autoriser la base de reconstruction, tout en conservant la protection de la base principale.

Commande utilisée avec les variables de connexion configurées pour PostgreSQL 18 :

    python scripts/run_ml_pipeline.py --db olist_bi_rebuild_test

Le pipeline automatisé a été utilisé pour l'intégration finale, sans réexécuter le notebook `04_evaluation_finale.ipynb`.

| Ensemble | Prédictions | Alertes |
|---|---:|---:|
| Entraînement | 71 865 | 15 086 |
| Test | 18 175 | 2 348 |
| Hors évaluation | 6 242 | 4 909 |
| Total | 96 282 | 22 343 |

Taux global d'alerte : 23,21 %.

Les huit contrôles SQL d'intégrité ont été validés.

### Comparaison des prédictions

Les 96 282 prédictions ont été comparées commande par commande avec la référence historique.

- Identifiants, dates de livraison, classes, modèles et ensembles identiques.
- 88 différences de représentation textuelle des scores : `0` contre `0.0`.
- Aucune différence numérique après comparaison exacte avec Decimal.
- Écart numérique maximal : 0.

La colonne `date_scoring` a été exclue de la comparaison, car elle dépend de la date d'exécution.

Les identifiants des 18 175 commandes de test ont également été vérifiés.

La matrice de confusion et les six métriques du Decision Tree ont été recalculées directement depuis PostgreSQL et correspondent aux résultats historiques.

### Backup final et livraison BI

- Fichier : `olist_bi_final_20261224.backup`.
- Taille : 89 554 601 octets.
- Format : archive PostgreSQL custom.
- SHA-256 : `36F133B5C8FD87EDD2DB86031E751CDD4292588AF26DFA65A2DAC21E9DDEADC3`.
- Lecture intégrale de l'archive : réussie.
- Restauration dans `olist_bi_final_test` : réussie.
- Volumes des tables de faits et des objets ML : conformes.
- Répartition des prédictions et des alertes : conforme.

Le backup enrichi a été transmis au pôle BI pour la validation finale du dashboard.

### Conclusion et périmètre

La reproductibilité du preprocessing, du réentraînement et du scoring ML est validée sur le Data Warehouse reconstruit.

Cette validation utilise le même jeu de test historique. Elle ne démontre pas la généralisation du modèle sur de nouvelles données.

Les performances prédictives restent modestes. Le test de restauration confirme les volumes contrôlés, sans comparaison exhaustive de toutes les lignes du Data Warehouse restauré.

La validation BI sur le backup final reste à effectuer.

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