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

- Un filtre temporel synchronisé entre les pages.
- Une navigation entre les cinq pages.
- Des interactions entre les visualisations.
- Des classements dynamiques.
- Des indicateurs recalculés selon le contexte de filtrage.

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