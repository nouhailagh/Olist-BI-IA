
# Olist — Business Intelligence & IA

## Présentation

Projet académique d'informatique décisionnelle.
ENSA de Tétouan — Année universitaire 2026-2027.

Le projet consiste à exploiter les données historiques
de la marketplace Olist afin d'améliorer la prise
de décision et d'anticiper le mécontentement des clients.

## Objectifs

- Concevoir un Data Warehouse.
- Automatiser l'acquisition des données.
- Mettre en place un pipeline ETL.
- Analyser les ventes et les performances logistiques.
- Étudier la satisfaction des clients.
- Évaluer les performances des vendeurs.
- Construire des dashboards Power BI.
- Prédire le mécontentement des clients.

## Source des données

Brazilian E-Commerce Public Dataset by Olist

https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

## Technologies prévues

- Python et Pandas
- API Kaggle
- PostgreSQL et pgAdmin
- SQL
- Draw.io
- Power BI et DAX
- Jupyter Notebook
- Scikit-learn
- Git et GitHub

## Architecture prévisionnelle

Kaggle → Python → PostgreSQL (SRC → STAGING → DW)
→ SQL / Power BI / Machine Learning

## Structure du projet

| Dossier | Description |
|---|---|
| data/raw | Données brutes |
| data/processed | Données transformées |
| notebooks | Exploration et Machine Learning |
| scripts | Scripts Python et automatisation |
| sql | Création, qualité, ETL et analyses |
| modeling | Modélisation décisionnelle |
| dashboard | Tableaux de bord Power BI |
| tests | Tests et validation |
| documentation | Rapport et présentation |

## Organisation Git

- main : version stable.
- develop : intégration du travail collectif.
- data-engineering : acquisition, modélisation et ETL.
- bi-analytics : analyses SQL et Power BI.
- machine-learning : modèles prédictifs.

## Sécurité

Les identifiants, les fichiers .env, les données brutes
et les fichiers temporaires ne sont pas versionnés.

## État du projet

En cours de développement.

Ce README sera enrichi progressivement.
