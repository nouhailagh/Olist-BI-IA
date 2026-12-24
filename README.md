# Olist — Business Intelligence & IA

## 1. Présentation

Projet académique d'informatique décisionnelle.

**ENSA de Tétouan — Année universitaire 2026-2027**

Le projet consiste à exploiter les données historiques de la marketplace Olist afin d'améliorer la prise de décision, d'analyser les performances commerciales et logistiques et d'anticiper le mécontentement des clients.

Il combine trois domaines complémentaires : Data Engineering, Business Intelligence et Machine Learning.

## 2. Objectifs

- Concevoir un Data Warehouse.
- Automatiser l'acquisition des données.
- Mettre en place un pipeline ETL.
- Garantir la qualité et la cohérence des données.
- Analyser les ventes et les performances logistiques.
- Étudier la satisfaction des clients.
- Évaluer les performances des vendeurs.
- Construire des dashboards Power BI.
- Prédire le mécontentement des clients.

## 3. Organisation de l'équipe

| Membre | Responsabilité | Branche Git |
|---|---|---|
| Insaf | Data Engineering | data-engineering |
| Sara | Business Intelligence | bi-analytics |
| Nouhaila | Machine Learning | machine-learning |

## 4. Source des données

**Brazilian E-Commerce Public Dataset by Olist**

https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

Le dataset contient des informations relatives aux commandes, clients, produits, vendeurs, paiements, avis clients et localisations géographiques.

| Données sources | Nombre de lignes |
|---|---:|
| Clients | 99 441 |
| Commandes | 99 441 |
| Articles de commandes | 112 650 |
| Paiements | 103 886 |
| Avis clients | 99 224 |
| Produits | 32 951 |
| Vendeurs | 3 095 |
| Traductions des catégories | 71 |
| Géolocalisations | 1 000 163 |
| **Total** | **1 550 922** |

## 5. Technologies

| Domaine | Technologies |
|---|---|
| Acquisition | Python, Kaggle, KaggleHub |
| Data Engineering | Python, SQL, Psycopg2 |
| Base de données | PostgreSQL, pgAdmin |
| Manipulation des données | Pandas, NumPy |
| Modélisation | Draw.io |
| Business Intelligence | Power BI, DAX |
| Machine Learning | Scikit-learn, Joblib |
| Visualisation | Matplotlib, Seaborn |
| Exploration | Jupyter Notebook |
| Collaboration | Git, GitHub |
| Développement | VS Code |

## 6. Architecture globale

    Kaggle — Dataset Olist
              |
              v
       Acquisition Python
              |
              v
    PostgreSQL — Base olist_bi
              |
              v
       SRC — Données brutes
              |
              v
       Contrôles qualité
              |
              v
       STAGING — Transformation
              |
              v
       DW — Data Warehouse
              |
       +------+------+
       |             |
       v             v
    Power BI    Machine Learning

L'architecture repose sur trois couches de données :

- **src :** conservation des données brutes.
- **staging :** nettoyage, agrégation et transformation.
- **dw :** stockage des dimensions et des faits pour les analyses décisionnelles.

### Intégration BI et Machine Learning

Les résultats du Machine Learning sont enregistrés
dans PostgreSQL, puis exploités dans Power BI.

    Data Warehouse PostgreSQL
              |
              v
       Machine Learning
              |
              v
    Prédictions et évaluation
          PostgreSQL
              |
              v
           Power BI
              |
       +------+------+
       |             |
       v             v
    Analyse      Performance
    prédictive       ML

Cette intégration complète les analyses descriptives
par une analyse prédictive du mécontentement client.

## 7. Modélisation du Data Warehouse

Le Data Warehouse repose sur un modèle dimensionnel comportant six dimensions et deux tables de faits.

### Dimensions

- dim_date
- dim_client
- dim_produit
- dim_vendeur
- dim_geographie
- dim_statut

### Tables de faits

| Table | Grain | Nombre de lignes |
|---|---|---:|
| fact_ventes | Une ligne par article de commande | 112 650 |
| fact_commandes | Une ligne par commande | 99 441 |

Les dimensions date et géographie sont utilisées selon plusieurs rôles afin de faciliter les analyses temporelles et géographiques.

Les documents de modélisation sont disponibles dans le dossier `modeling`.

## 8. Structure du projet

| Dossier ou fichier | Description |
|---|---|
| data/raw | Données brutes locales |
| data/processed | Données transformées locales |
| notebooks | Exploration et Machine Learning |
| scripts | Scripts Python et automatisation |
| sql | Création, qualité, transformation et ETL |
| modeling | Modélisation décisionnelle |
| dashboard | Tableaux de bord Power BI |
| tests | Tests et validation |
| doc | Documentation technique Data Engineering |
| documentation | Rapport et présentation |
| .env.example | Modèle de configuration |
| .gitignore | Règles d'exclusion Git |
| requirements.txt | Dépendances Python |
| README.md | Documentation principale |

## 9. Installation et configuration

### 9.1. Prérequis

- Python 3.
- PostgreSQL.
- Git.
- Un environnement de développement Python.
- Une connexion Internet pour le téléchargement initial du dataset.

Power BI Desktop est nécessaire pour les travaux de Business Intelligence.

### 9.2. Création de l'environnement virtuel

Depuis la racine du projet, sous Windows PowerShell :

    python -m venv .venv

### 9.3. Installation des dépendances

    .\.venv\Scripts\python.exe -m pip install -r requirements.txt

### 9.4. Création de la base PostgreSQL

Créer une base de données nommée `olist_bi` depuis pgAdmin ou PostgreSQL.

Les schémas et les tables seront créés automatiquement lors de l'exécution du pipeline.

### 9.5. Configuration des variables d'environnement

Copier le fichier `.env.example` vers `.env` :

    Copy-Item .env.example .env

Cette commande est destinée à une première installation, lorsque le fichier `.env` n'existe pas encore.

Renseigner ensuite les paramètres de connexion dans `.env` :

    DB_HOST=localhost
    DB_PORT=5432
    DB_NAME=olist_bi
    DB_USER=postgres
    DB_PASSWORD=VOTRE_MOT_DE_PASSE
    KAGGLE_DATASET=olistbr/brazilian-ecommerce
    RAW_DATA_DIR=data/raw
    PROCESSED_DATA_DIR=data/processed

Adapter les paramètres à la configuration PostgreSQL locale.

Ne jamais publier le fichier `.env` sur GitHub.

## 10. Exécution du pipeline ETL

Depuis la racine du projet :

    .\.venv\Scripts\python.exe scripts/run_pipeline.py

Le pipeline exécute automatiquement les étapes suivantes :

| Étape | Fichier | Description |
|---|---|---|
| 1 | sql/creation.sql | Création des schémas et tables sources |
| 2 | scripts/import_postgres.py | Acquisition et importation des données |
| 3 | sql/qualite.sql | Contrôles qualité |
| 4 | sql/staging.sql | Nettoyage et transformation |
| 5 | sql/datawarehouse.sql | Création du Data Warehouse |
| 6 | sql/etl.sql | Chargement des dimensions et des faits |
| 7 | tests/validation.sql | Validation automatique |

Le pipeline effectue un rechargement complet des données. Il doit être exécuté sur une base dédiée au projet.


> **Attention :** apres integration du Machine Learning,
> ne pas relancer directement le pipeline ETL.
> Les vues ML et la table des predictions introduisent
> des dependances PostgreSQL.
> Sauvegarder les predictions avant toute reconstruction
> et consulter la documentation ML.
> La procédure de reconstruction complète depuis Kaggle a été validée le 24 décembre 2026.
> La reproductibilité du réentraînement et du scoring ML a également été confirmée.

## 11. Résultats Data Engineering

Dernière exécution validée : **20 décembre 2026**.

| Indicateur | Résultat |
|---|---|
| Lignes sources importées | 1 550 922 |
| Tables sources | 9 |
| Schémas PostgreSQL | 3 |
| Dimensions | 6 |
| Lignes fact_ventes | 112 650 |
| Lignes fact_commandes | 99 441 |
| Étapes du pipeline réussies | 7/7 |
| Tests automatiques | Validés |
| Durée d'exécution locale | 52,22 secondes |
| Statut du pipeline | Succès |

La durée correspond à une exécution locale avec le dataset déjà disponible dans le cache KaggleHub.

## 12. Business Intelligence

La partie BI exploite le Data Warehouse PostgreSQL
pour construire un tableau de bord interactif intégrant
les analyses descriptives et les résultats prédictifs.

### Pages du tableau de bord

| Page | Objectif |
|---|---|
| Vue d'ensemble | Synthèse des principaux KPI |
| Ventes | Analyse des performances commerciales |
| Logistique | Analyse des délais et retards de livraison |
| Satisfaction | Analyse des avis et de la satisfaction client |
| Vendeurs | Analyse des performances des vendeurs |
| Analyse prédictive | Identification des commandes à risque de mécontentement |
| Performance ML | Évaluation du modèle Decision Tree |

### Intégration du Machine Learning

Les résultats du Machine Learning sont intégrés dans
Power BI à partir des objets PostgreSQL suivants :

- `dw.score_mecontentement`
- `dw.vue_evaluation_ml`

| Indicateur | Résultat |
|---|---:|
| Commandes analysées | 96 282 |
| Commandes avec alerte | 22 343 |
| Commandes sans alerte | 73 939 |
| Taux d'alertes | 23,21 % |

La page Performance ML présente les métriques du modèle,
la matrice de confusion et une interprétation des résultats.

Les alertes constituent un outil d'aide à la décision
et nécessitent une validation humaine.

### Configuration du dashboard final

- Serveur PostgreSQL : `localhost:5432`
- Base locale finale : `olist_bi_ml_final`
- Schéma : `dw`
- Mode de connexion : Import

Pour actualiser le dashboard sur un autre poste,
restaurer la base finale contenant les objets BI et ML,
adapter les paramètres des sources de données dans
Power BI Desktop, puis actualiser les données.

### Principaux indicateurs décisionnels

| Indicateur | Résultat |
|---|---:|
| Chiffre d'affaires | 13 591 643,70 R$ |
| Nombre de commandes | 99 441 |
| Panier moyen | 137,75 R$ |
| Délai moyen de livraison | 12,50 jours |
| Taux de retard | 6,77 % |
| Note moyenne | 4,09 / 5 |

Les six indicateurs ont été comparés aux résultats
des requêtes SQL exécutées sur la base finale
`olist_bi_ml_final` le 24 décembre 2026.

Les résultats affichés dans Power BI sont conformes
aux résultats PostgreSQL.

### Livrables

- [Dashboard Power BI](dashboard/Olist_Dashboard.pbix)
- [Analyses SQL](sql/analyse.sql)
- [Documentation BI](documentation/Documentation_BI.md)
- [Mesures DAX](documentation/Mesures_DAX.md)
- [Validation BI](documentation/Validation_BI.md)

Le dashboard final comporte sept pages.
Sa validation fonctionnelle locale après intégration
du Machine Learning a été réalisée le 23 décembre 2026.

### Aperçu du dashboard Power BI

#### 1. Vue d'ensemble

![Vue d'ensemble](dashboard/screenshots/01_vue_ensemble.png)

#### 2. Ventes

![Ventes](dashboard/screenshots/02_ventes.png)

#### 3. Logistique

![Logistique](dashboard/screenshots/03_logistique.png)

#### 4. Satisfaction

![Satisfaction](dashboard/screenshots/04_satisfaction.png)

#### 5. Vendeurs

![Vendeurs](dashboard/screenshots/05_vendeurs.png)

#### 6. Analyse prédictive

![Analyse prédictive](dashboard/screenshots/06_analyse_predictive.png)

#### 7. Performance ML

![Performance ML](dashboard/screenshots/07_performance_ml.png)


## 13. Machine Learning

Objectif : predire le risque de mecontentement
des clients des la livraison, avant leur avis.

Classification binaire :
- Score client de 1 ou 2 : mecontentement.
- Score client de 3 a 5 : non-mecontentement.

### Methodologie

- 8 variables explicatives.
- Separation chronologique des donnees.
- Prevention des fuites de donnees.
- Pretraitement avec Scikit-learn.
- Optimisation des hyperparametres.
- Comparaison Decision Tree et Random Forest.

### Resultats

| Indicateur | Nombre |
|---|---:|
| Commandes exploitables | 90 872 |
| Entrainement | 71 865 |
| Test | 18 175 |
| Exclusions temporelles | 832 |
| Commandes scorees | 96 282 |
| Alertes de mecontentement | 22 343 |

### Performances sur le jeu de test

| Metrique | Decision Tree | Random Forest |
|---|---:|---:|
| Accuracy | 83,90 % | 81,89 % |
| Precision | 20,91 % | 19,10 % |
| Recall | 31,47 % | 34,29 % |
| F1-score | 25,13 % | 24,54 % |
| ROC-AUC | 0,6251 | 0,6367 |

Le Decision Tree est retenu selon le F1-score
de validation et sa simplicite.

Les performances restent modestes.
Les scores ne sont pas des probabilites calibrees.

### Integration PostgreSQL

- `dw.vue_apprentissage`
- `dw.vue_scoring`
- `dw.score_mecontentement`
- `dw.vue_evaluation_ml`

Les predictions sont disponibles dans PostgreSQL
pour une exploitation decisionnelle.

### Validation de reproductibilité ML

Validation réalisée le **23 décembre 2026** sur la base isolée `olist_bi_test`.

| Contrôle | Résultat |
|---|---|
| Compatibilité du modèle sauvegardé | Validée |
| Exécution du pipeline ML | Réussie |
| Prédictions reproduites | 96 282 / 96 282 |
| Écarts individuels sur les champs comparés | 0 |
| Contrôles SQL d'intégrité | 8/8 réussis |
| Matrice de confusion | Conforme |
| Recalcul des métriques avec Scikit-learn | Conforme |
| Base principale olist_bi | Préservée |

La reproductibilité du scoring avec le modèle Decision Tree sauvegardé est confirmée sur le Data Warehouse existant.

Cette validation ne constitue pas un nouveau réentraînement du modèle.

La reconstruction complète depuis Kaggle a été validée le 24 décembre 2026, suivie de la validation ML et des contrôles fonctionnels BI.

Les détails de la validation sont disponibles dans la [documentation ML](documentation/Documentation_ML.md).


### Reproduction


Creer la vue avec `modeling/vue_apprentissage.sql`,
puis executer les notebooks dans cet ordre :

1. `01_preprocessing_ml.ipynb`
2. `02_decision_tree.ipynb`
3. `03_random_forest.ipynb`
4. `04_evaluation_finale.ipynb`

Consulter la [documentation ML](documentation/Documentation_ML.md)
pour les instructions detaillees.

### Validation ML après reconstruction du Data Warehouse

Validation réalisée le **24 décembre 2026** sur la base isolée `olist_bi_rebuild_test`, sous PostgreSQL 18.7.

| Contrôle | Résultat |
|---|---|
| Reconstruction du dataset ML | Identique |
| Réentraînement Decision Tree | Validé |
| Réentraînement Random Forest | Validé |
| Prédictions reproduites | 96 282 / 96 282 |
| Différences numériques des scores | 0 |
| Contrôles SQL ML | 8/8 réussis |
| Identifiants du jeu de test | 18 175 conformes |
| Matrice de confusion et métriques | Conformes |
| Création du backup final | Réussie |
| Restauration du backup final | Validée |
| Livraison au pôle BI | Effectuée |

Le backup `olist_bi_final_20261224.backup` contient le Data Warehouse reconstruit et les prédictions ML.

La reproductibilité du réentraînement et du scoring est validée sur les données historiques.

La validation fonctionnelle du dashboard Power BI sur la base restaurée `olist_bi_ml_final` a été réalisée le 24 décembre 2026.

Les sept pages sont opérationnelles et les six KPI principaux sont conformes aux résultats PostgreSQL.

Consulter la [documentation ML](documentation/Documentation_ML.md) pour les résultats détaillés.

## 14. Documentation

### Data Engineering

- [Documentation technique](doc/data_engineering.md)
- [Rapport qualite](doc/rapport_qualite.md)
- [Modelisation decisionnelle](modeling/)

### Business Intelligence

- [Documentation BI](documentation/Documentation_BI.md)
- [Mesures DAX](documentation/Mesures_DAX.md)
- [Validation BI](documentation/Validation_BI.md)

### Machine Learning

- [Documentation ML](documentation/Documentation_ML.md)
- [Definition des variables](modeling/definition_variables_ml.md)
- [Notebooks](notebooks/)

## 15. Organisation Git

| Branche | Rôle |
|---|---|
| main | Version stable |
| develop | Intégration du travail collectif |
| data-engineering | Acquisition, modélisation et ETL |
| bi-analytics | Analyses SQL et Power BI |
| machine-learning | Modèles prédictifs |

Chaque membre travaille sur sa branche avant l'intégration des contributions dans la branche develop.

## 16. Sécurité et bonnes pratiques

- Ne pas versionner les identifiants de connexion.
- Ne pas publier le fichier `.env`.
- Ne pas versionner l'environnement virtuel `.venv`.
- Ne pas publier les données brutes et les fichiers temporaires.
- Utiliser une base PostgreSQL dédiée au projet.
- Contrôler l'espace disque disponible avant les chargements.
- Vérifier les résultats des tests avant l'intégration du code.

## 17. État du projet

| Composant | État |
|---|---|
| Exploration des données | Réalisée |
| Modélisation dimensionnelle | Réalisée |
| Acquisition des données | Réalisée |
| Contrôles qualité | Réalisés |
| Pipeline ETL | Validé après reconstruction complète |
| Data Warehouse | Réalisé et validé |
| Business Intelligence | Réalisée |
| Machine Learning | Réalisé et validé |
| Reproductibilité du scoring ML | Validée |
| Contrôles SQL ML | 8/8 réussis |
| Recalcul indépendant des performances ML | Validé |
| Prédictions PostgreSQL | 96 282 |
| Fusion initiale des trois branches | Réalisée |
| Validation des comptages PostgreSQL | Réalisée |
| Intégration ML dans Power BI | Validée |
| Page Analyse prédictive | Réalisée |
| Page Performance ML | Réalisée |
| Dashboard final | 7 pages |
| Validation fonctionnelle Power BI | Validée le 24 décembre 2026 |
| Intégration du dashboard final dans develop | Réalisée |
| Reconstruction complète depuis Kaggle | Validée |
| Reproductibilité du réentraînement ML | Validée |
| Backup final enrichi ML | Restauré et validé |
| Captures du dashboard | 7/7 disponibles sur GitHub |
| Validation collective ETL + ML + BI | Contrôles réalisés sur la base finale |

Les trois composantes initiales sont réunies dans
la branche develop.

La version finale du dashboard intègre les analyses
descriptives, les prédictions du mécontentement client
et les performances du modèle Machine Learning.
