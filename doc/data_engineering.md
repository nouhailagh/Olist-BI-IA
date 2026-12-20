# Documentation technique — Data Engineering

## 1. Présentation du projet

- **Projet :** Olist BI & IA
- **Responsable :** Insaf
- **Branche Git :** `data-engineering`
- **Source :** Brazilian E-Commerce Public Dataset by Olist (Kaggle)

L'objectif de cette partie est de construire un pipeline ETL automatisé permettant de collecter, contrôler, nettoyer, transformer et intégrer les données dans un Data Warehouse PostgreSQL exploitable pour la Business Intelligence et le Machine Learning.

## 2. Technologies utilisées

| Technologie | Utilisation |
|---|---|
| Python | Automatisation du pipeline ETL |
| PostgreSQL | Stockage et transformation des données |
| SQL | Nettoyage, modélisation et chargement |
| KaggleHub | Récupération du dataset |
| Psycopg2 | Connexion Python à PostgreSQL |
| Python-dotenv | Gestion des variables d'environnement |
| pgAdmin 4 | Administration de la base de données |
| VS Code | Développement |
| Git et GitHub | Gestion des versions et collaboration |

## 3. Architecture des données

La base de données `olist_bi` est organisée en trois schémas :

    Dataset Kaggle
          |
          v
    src — Données brutes
          |
          v
    Contrôles qualité
          |
          v
    staging — Données nettoyées
          |
          v
    dw — Data Warehouse
          |
          v
    Business Intelligence / Machine Learning

### 3.1. Schéma src

Le schéma `src` conserve les données sources importées depuis les fichiers CSV.

| Table | Nombre de lignes |
|---|---:|
| customers | 99 441 |
| orders | 99 441 |
| order_items | 112 650 |
| payments | 103 886 |
| reviews | 99 224 |
| products | 32 951 |
| sellers | 3 095 |
| category_translation | 71 |
| geolocation | 1 000 163 |
| **Total** | **1 550 922** |

### 3.2. Schéma staging

Le schéma `staging` contient les données nettoyées, transformées et préparées pour le Data Warehouse.

Les principales transformations sont :

- Traitement des valeurs manquantes.
- Normalisation des données textuelles.
- Déduplication des avis clients.
- Agrégation des paiements par commande.
- Agrégation des données géographiques par code postal.
- Traduction des catégories de produits.
- Calcul des délais de livraison.
- Identification des anomalies temporelles et financières.
- Calcul des montants des ventes.
- Création de l'indicateur de mécontentement client.

### 3.3. Schéma dw

Le schéma `dw` contient le modèle décisionnel organisé autour de six dimensions et deux tables de faits.

## 4. Modélisation dimensionnelle

### 4.1. Tables de dimensions

| Dimension | Description |
|---|---|
| dim_date | Informations calendaires |
| dim_client | Identification des clients uniques |
| dim_produit | Caractéristiques et catégories des produits |
| dim_vendeur | Identification des vendeurs |
| dim_geographie | Localisation des clients et vendeurs |
| dim_statut | Statuts des commandes |

### 4.2. Tables de faits

**fact_ventes**

- Grain : une ligne par article de commande.
- Clé métier : order_id et order_item_id.
- Nombre de lignes : 112 650.
- Mesures : quantité, prix, frais de transport et montant total.

**fact_commandes**

- Grain : une ligne par commande.
- Clé métier : order_id.
- Nombre de lignes : 99 441.
- Mesures : montants, paiements, délais de livraison, retards et satisfaction client.

### 4.3. Dimensions à rôles multiples

La dimension date est utilisée pour :

- La date d'achat.
- La date de livraison réelle.
- La date de livraison estimée.

La dimension géographie est utilisée pour :

- La localisation du client.
- La localisation du vendeur.

Cette organisation permet de mutualiser les dimensions et de faciliter les analyses décisionnelles.

## 5. Organisation du pipeline ETL

| Étape | Fichier | Description |
|---|---|---|
| 1 | sql/creation.sql | Création des schémas et tables sources |
| 2 | scripts/import_postgres.py | Téléchargement et importation des données |
| 3 | sql/qualite.sql | Contrôles de qualité des données |
| 4 | sql/staging.sql | Nettoyage et transformation |
| 5 | sql/datawarehouse.sql | Création des dimensions et des faits |
| 6 | sql/etl.sql | Chargement du Data Warehouse |
| 7 | tests/validation.sql | Tests automatiques de validation |

Le fichier `scripts/run_pipeline.py` orchestre l'ensemble de ces étapes.

## 6. Configuration et exécution

### 6.1. Prérequis

- Python 3.
- PostgreSQL.
- Une base de données nommée `olist_bi`.
- Les dépendances Python du projet.
- Un accès au dataset Kaggle lors du téléchargement initial.

### 6.2. Variables d'environnement

La configuration de connexion est stockée dans un fichier `.env` local.

Les variables utilisées sont :

- DB_HOST
- DB_PORT
- DB_NAME
- DB_USER
- DB_PASSWORD
- KAGGLE_DATASET
- RAW_DATA_DIR
- PROCESSED_DATA_DIR

Le fichier `.env` ne doit jamais être publié sur GitHub.

Le fichier `.env.example` sert de modèle de configuration pour les membres de l'équipe.

### 6.3. Exécution automatique

Depuis la racine du projet, sous Windows PowerShell :

    .\.venv\Scripts\python.exe scripts/run_pipeline.py

Le pipeline exécute automatiquement les sept étapes dans leur ordre de dépendance.

## 7. Gestion des erreurs et des transactions

Le pipeline utilise :

- Des transactions PostgreSQL.
- La validation des modifications avec commit.
- L'annulation des modifications avec rollback en cas d'erreur.
- La fermeture des connexions.
- La journalisation des étapes.
- L'arrêt du pipeline en cas d'échec.

Les transactions du chargement ETL sont gérées par le script Python afin d'éviter une double gestion des transactions.

Le pipeline réalise un rechargement complet des données. Il ne s'agit pas d'un chargement incrémental.

## 8. Tests et résultats

Les contrôles automatiques permettent notamment de vérifier :

- Les volumes des données.
- L'unicité des clés métier.
- L'intégrité référentielle.
- La cohérence des montants financiers.
- La cohérence des données entre les différentes couches.
- Le respect du grain des tables de faits.

### Résultats de la dernière exécution

| Indicateur | Résultat |
|---|---|
| Date de validation | 20/12/2026 |
| Lignes sources importées | 1 550 922 |
| Tables sources | 9 |
| Dimensions | 6 |
| Tables de faits | 2 |
| Étapes réussies | 7/7 |
| Tests automatiques | Validés |
| Durée totale | 52,22 secondes |
| Statut | Succès |

La durée correspond à une exécution locale avec le dataset déjà disponible dans le cache KaggleHub.

## 9. Exploitation par les autres membres de l'équipe

### Business Intelligence — Sara

Le Data Warehouse permet de construire des tableaux de bord portant sur :

- Le chiffre d'affaires.
- Les ventes par période.
- Les catégories de produits.
- Les performances des vendeurs.
- La répartition géographique.
- Les délais de livraison.
- La satisfaction client.

### Machine Learning — Nouhaila

Les données préparées permettent de construire un modèle de prédiction du mécontentement client.

La variable cible `is_dissatisfied` correspond aux avis dont le score est inférieur ou égal à 2.

Les variables explicatives doivent être sélectionnées en fonction du moment de prédiction afin d'éviter les fuites de données.

## 10. Limites et améliorations possibles

- Mise en place d'un chargement incrémental.
- Planification automatique des exécutions.
- Conservation des journaux dans des fichiers.
- Surveillance de l'espace disque.
- Renforcement de la gestion des interruptions de connexion.
- Mise en place de tests supplémentaires.

## 11. Conclusion

La partie Data Engineering fournit un Data Warehouse structuré, alimenté par un pipeline ETL automatisé et validé.

Cette infrastructure constitue une base commune pour les travaux de Business Intelligence et de Machine Learning du projet Olist BI & IA.