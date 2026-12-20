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

La partie Business Intelligence vise à exploiter le Data Warehouse pour construire des tableaux de bord interactifs avec Power BI.

Les principaux axes d'analyse sont :

- Évolution du chiffre d'affaires.
- Analyse des ventes par période.
- Performance des catégories de produits.
- Performance des vendeurs.
- Répartition géographique des ventes.
- Délais et retards de livraison.
- Satisfaction des clients.

## 13. Machine Learning

La partie Machine Learning vise à prédire le mécontentement des clients à partir des données historiques.

La variable cible `is_dissatisfied` est définie à partir du score des avis clients :

- Score inférieur ou égal à 2 : client mécontent.
- Score supérieur à 2 : client non mécontent.

Les commandes sans score exploitable ne disposent pas d'une cible connue.

L'approche prévue comprend :

- Sélection et préparation des variables explicatives.
- Sélection des commandes livrées.
- Analyse exploratoire.
- Séparation chronologique des données.
- Prévention des fuites de données.
- Entraînement des modèles de classification.
- Évaluation des performances.
- Intégration des résultats prédictifs dans PostgreSQL.

## 14. Documentation

La documentation Data Engineering est disponible dans les fichiers suivants :

- [Documentation technique](doc/data_engineering.md)
- [Rapport de qualité des données](doc/rapport_qualite.md)
- [Modélisation décisionnelle](modeling/)

Le dossier `documentation` est destiné au rapport académique et à la présentation du projet.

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
| Nettoyage et transformation | Réalisés |
| Data Warehouse | Réalisé |
| Pipeline ETL automatisé | Validé |
| Tests automatiques | Validés |
| Documentation Data Engineering | Rédigée |
| Business Intelligence | À compléter par la responsable BI |
| Machine Learning | À compléter par la responsable ML |
| Intégration globale | À réaliser |

Le projet reste en cours de développement collectif.

Ce README sera enrichi progressivement avec les résultats des analyses décisionnelles et des modèles prédictifs.