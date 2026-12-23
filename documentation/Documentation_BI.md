# Documentation BI — Olist Brazilian E-Commerce

## 1. Présentation du projet

Ce projet d'informatique décisionnelle vise à analyser les performances de la marketplace brésilienne Olist sur la période 2016–2018.

L'objectif est de transformer les données transactionnelles en indicateurs décisionnels permettant de faciliter le pilotage commercial, logistique et opérationnel de la plateforme.

## 2. Objectifs de la partie BI

- Analyser les performances commerciales.
- Évaluer les délais et les retards de livraison.
- Mesurer la satisfaction des clients.
- Identifier les vendeurs les plus performants.
- Détecter les vendeurs nécessitant une surveillance.
- Fournir un tableau de bord interactif facilitant la prise de décision.

## 3. Architecture décisionnelle

La solution BI repose sur les composants suivants :

- **Source de données :** Olist Brazilian E-Commerce Dataset.
- **ETL :** extraction, transformation et chargement des données.
- **Data Warehouse :** PostgreSQL, schéma `dw`.
- **Analyse décisionnelle :** 36 requêtes SQL.
- **Calcul des indicateurs :** mesures DAX.
- **Visualisation :** Microsoft Power BI Desktop.
- **Gestion des versions :** Git et GitHub.

## 4. Volumétrie des données

| Table | Nombre de lignes |
|---|---:|
| fact_commandes | 99 441 |
| fact_ventes | 112 650 |
| dim_vendeur | 3 095 |

La table `fact_commandes` possède un grain commande, tandis que `fact_ventes` possède un grain article de commande. Cette distinction permet d'éviter les doubles comptages lors du calcul des indicateurs.

## 5. Présentation du tableau de bord

### 5.1. Vue d'ensemble

Cette page présente une synthèse des performances globales de la marketplace.

Principaux indicateurs :

- Chiffre d'affaires.
- Nombre de commandes.
- Panier moyen.
- Délai moyen de livraison.
- Taux de retard.
- Note moyenne des clients.

### 5.2. Analyse des ventes

Cette page permet d'étudier les performances commerciales à travers l'évolution mensuelle du chiffre d'affaires, les catégories de produits, la répartition géographique des ventes et la croissance mensuelle.

### 5.3. Analyse logistique

Cette page analyse les délais de livraison, le respect des dates estimées, les retards par État et les frais de transport.

### 5.4. Analyse de la satisfaction

Cette page étudie la distribution des notes, l'évolution de la satisfaction et la relation entre les retards de livraison et les évaluations des clients.

### 5.5. Analyse des vendeurs

Cette page permet d'analyser :

- Le nombre de vendeurs actifs.
- Le chiffre d'affaires moyen par vendeur.
- La note moyenne des vendeurs.
- Le Top 10 des vendeurs par chiffre d'affaires.
- Le classement des vendeurs par État.
- Les vendeurs à surveiller.

Un vendeur est considéré comme étant à surveiller lorsqu'il possède au moins 20 commandes distinctes et une note moyenne strictement inférieure à 3/5.

### 5.6. Analyse prédictive

Cette page exploite les résultats du modèle Machine Learning Decision Tree afin d'identifier les commandes présentant un risque de mécontentement client.

Les principaux indicateurs sont :

- Nombre de commandes analysées.
- Nombre de commandes avec alerte.
- Nombre de commandes sans alerte.
- Taux d'alertes.

Les visualisations proposées sont :

- Répartition des alertes.
- Évolution mensuelle du taux d'alertes selon la date d'achat.
- Taux d'alertes selon le statut de livraison.
- Taux d'alertes par tranche de retard.

Le filtre par année permet d'analyser dynamiquement les prédictions selon la période sélectionnée.

### 5.7. Performance ML

Cette page présente les performances du modèle Decision Tree sur l'ensemble de test.

Les principaux indicateurs sont :

- Accuracy.
- Précision.
- Recall.
- F1-score.
- ROC AUC.
- Nombre de commandes testées.

La page comporte également une matrice de confusion, un graphique de comparaison des métriques et une interprétation des performances du modèle.

Contrairement aux autres pages, cette page présente les résultats de référence sur l'ensemble de test complet, sans filtre temporel.

## 6. Principaux résultats

| Indicateur | Valeur |
|---|---:|
| Chiffre d'affaires brut | 13 591 643,70 R$ |
| Nombre total de commandes | 99 441 |
| Commandes avec articles | 98 666 |
| Panier moyen commercial | 137,75 R$ |
| Commandes livrées | 96 478 |
| Délai moyen de livraison | 12,50 jours |
| Commandes en retard | 6 534 |
| Taux de retard | 6,77 % |
| Commandes évaluées | 98 673 |
| Note moyenne client | 4,09/5 |
| Taux de satisfaction | 77,07 % |
| Taux d'insatisfaction | 14,69 % |
| Nombre de vendeurs actifs | 3 095 |
| CA moyen par vendeur | 4 391,48 R$ |
| Note moyenne des vendeurs | 4,00/5 |
| Vendeurs à surveiller | 7 |

## 7. Règles de gestion

- Le chiffre d'affaires brut exclut les frais de transport et inclut tous les statuts de commande.
- Le panier moyen commercial est calculé sur les commandes contenant des articles.
- Le taux de retard concerne les commandes livrées dont le retard est calculable.
- Les commandes sans avis sont exclues du calcul des indicateurs de satisfaction.
- Les notes de 1 et 2 correspondent à l'insatisfaction.
- La note de 3 correspond à une satisfaction neutre.
- Les notes de 4 et 5 correspondent à la satisfaction.
- Les évaluations des vendeurs sont calculées sans duplication des commandes pour un même vendeur.

## 8. Interactivité

Le tableau de bord propose :

- Une navigation entre les sept pages.
- Un filtre temporel sur les pages d'analyse métier et d'analyse prédictive.
- Des interactions entre les visualisations.
- Des classements dynamiques.
- Des indicateurs recalculés selon le contexte de filtrage.

La page Performance ML constitue une exception : les interactions susceptibles de modifier les métriques de référence sont désactivées afin de conserver une évaluation cohérente sur l'ensemble de test complet.

## 9. Interprétation décisionnelle

Les résultats montrent une satisfaction globalement positive, avec une note moyenne de 4,09/5.

Cependant, les 6 534 commandes livrées en retard et les 14,69 % de commandes évaluées négativement constituent des axes d'amélioration.

L'identification de sept vendeurs à surveiller permet également de cibler les actions de suivi et d'accompagnement.

## 10. Limites

- Les données sont historiques et couvrent uniquement la période 2016–2018.
- Les 768 commandes sans avis ne sont pas prises en compte dans les indicateurs de satisfaction.
- Huit commandes livrées présentent un retard non calculable.
- Une association entre retard et insatisfaction ne démontre pas nécessairement une relation causale.
- Le chiffre d'affaires brut ne représente pas le bénéfice net de la marketplace.

## 11. Conclusion

La solution BI développée permet de centraliser, analyser et visualiser les performances de la marketplace Olist.

L'intégration de PostgreSQL, SQL, DAX et Power BI fournit un environnement décisionnel interactif couvrant les quatre axes principaux : ventes, logistique, satisfaction et vendeurs.

Les principaux indicateurs ont été comparés aux résultats PostgreSQL afin de vérifier leur cohérence avec les données du Data Warehouse.

## 12. Intégration du Machine Learning dans Power BI

### 12.1. Connexion à la base de données finale

Le tableau de bord est connecté au Data Warehouse PostgreSQL enrichi par les résultats du Machine Learning.

Configuration locale utilisée :

- Serveur : `localhost:5432`
- Base de données : `olist_bi_final`
- Schéma : `dw`
- Mode de connexion : Import

### 12.2. Sources de données Machine Learning

Deux objets PostgreSQL supplémentaires sont intégrés dans Power BI :

| Objet | Description |
|---|---|
| `dw.score_mecontentement` | Résultats du scoring des commandes |
| `dw.vue_evaluation_ml` | Résultats de l'évaluation du modèle sur l'ensemble de test |

Les deux objets sont associés à la table `fact_commandes` à travers le champ `order_id`, en respectant le grain commande.

### 12.3. Résultats de l'analyse prédictive

| Indicateur | Valeur |
|---|---:|
| Commandes analysées | 96 282 |
| Commandes avec alerte | 22 343 |
| Commandes sans alerte | 73 939 |
| Taux d'alertes | 23,21 % |

Une alerte correspond à une classe prédite égale à 1. Elle indique un risque de mécontentement prédit par le modèle et non une insatisfaction réelle confirmée.

### 12.4. Performances du modèle Decision Tree

| Métrique | Valeur |
|---|---:|
| Commandes testées | 18 175 |
| Accuracy | 83,90 % |
| Précision | 20,91 % |
| Recall | 31,47 % |
| F1-score | 25,13 % |
| ROC AUC | 0,6251 |

Les métriques sont calculées à partir des classes réelles et prédites, à l'exception du ROC AUC, dont la valeur de référence est issue de l'évaluation Machine Learning.

### 12.5. Limites et interprétation

Malgré une exactitude globale élevée, le modèle présente une précision et un rappel limités.

Le déséquilibre des classes nécessite une interprétation prudente de l'Accuracy.

Les scores produits ne doivent pas être interprétés comme des probabilités calibrées de mécontentement.

Les alertes constituent un outil d'aide à la décision permettant de prioriser les commandes à surveiller. Elles nécessitent une validation humaine et ne doivent pas être considérées comme des décisions automatiques définitives.

### 12.6. Actualisation du tableau de bord

Pour actualiser les données sur un autre poste :

1. Restaurer la base PostgreSQL finale contenant les objets BI et ML.
2. Ouvrir le fichier `dashboard/Olist_Dashboard.pbix`.
3. Accéder aux paramètres des sources de données dans Power BI Desktop.
4. Adapter le serveur, le nom de la base et les identifiants PostgreSQL.
5. Actualiser les données.
6. Vérifier les indicateurs BI et ML.

En cas de réentraînement du modèle, la valeur de référence du ROC AUC doit également être mise à jour.