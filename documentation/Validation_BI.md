# Rapport de validation BI — Olist Brazilian E-Commerce

## 1. Objectif de la validation

Cette phase vise à vérifier la cohérence des indicateurs décisionnels calculés dans Power BI avec les résultats des requêtes SQL exécutées sur le Data Warehouse PostgreSQL.

La validation porte sur :

- La volumétrie des données.
- L'exécution des requêtes SQL.
- La cohérence des indicateurs SQL et DAX.
- Les règles de gestion.
- Le fonctionnement interactif du tableau de bord.

Date de validation : 20 décembre 2026.

## 2. Environnement de validation

| Composant | Technologie |
|---|---|
| Base de données | PostgreSQL |
| Base | olist_bi |
| Schéma décisionnel | dw |
| Administration | pgAdmin 4 |
| Visualisation | Power BI Desktop |
| Langages | SQL et DAX |
| Période analysée | 2016–2018 |

## 3. Validation de la volumétrie

| Table | Volume attendu | Volume obtenu | Résultat |
|---|---:|---:|---|
| fact_commandes | 99 441 | 99 441 | Conforme |
| fact_ventes | 112 650 | 112 650 | Conforme |
| dim_vendeur | 3 095 | 3 095 | Conforme |

Les trois contrôles de volumétrie correspondent aux valeurs de référence.

## 4. Validation des indicateurs commerciaux

| Indicateur | PostgreSQL | Power BI | Résultat |
|---|---:|---:|---|
| Chiffre d'affaires brut | 13 591 643,70 R$ | 13,59 M R$ | Conforme |
| Nombre de commandes | 99 441 | 99 441 | Conforme |
| Panier moyen commercial | 137,75 R$ | 137,75 R$ | Conforme |

Le panier moyen commercial est calculé sur les 98 666 commandes contenant des articles. Les 775 commandes sans articles sont exclues de son dénominateur.

## 5. Validation des indicateurs logistiques

| Indicateur | PostgreSQL | Power BI | Résultat |
|---|---:|---:|---|
| Commandes livrées | 96 478 | 96K | Conforme |
| Délai moyen de livraison | 12,50 jours | 12,50 jours | Conforme |
| Commandes en retard | 6 534 | 7K | Conforme |
| Taux de retard | 6,77 % | 6,77 % | Conforme |

Parmi les commandes livrées :

- 96 470 commandes disposent d'un retard calculable.
- 89 936 commandes sont livrées à temps ou en avance.
- 6 534 commandes sont livrées en retard.
- 8 commandes sont exclues du calcul du taux de retard en raison de données non évaluables.

## 6. Validation des indicateurs de satisfaction

| Indicateur | PostgreSQL | Power BI | Résultat |
|---|---:|---:|---|
| Commandes évaluées | 98 673 | 99K | Conforme |
| Note moyenne | 4,09/5 | 4,09/5 | Conforme |
| Taux d'insatisfaction | 14,69 % | 14,69 % | Conforme |
| Taux de satisfaction | 77,07 % | 77,07 % | Conforme |

Les 768 commandes sans avis sont exclues du calcul des indicateurs de satisfaction.

Les évaluations sont réparties en trois catégories :

- Clients satisfaits : notes de 4 ou 5.
- Clients neutres : note de 3.
- Clients insatisfaits : notes de 1 ou 2.

## 7. Validation des indicateurs vendeurs

| Indicateur | PostgreSQL | Power BI | Résultat |
|---|---:|---:|---|
| Vendeurs actifs | 3 095 | 3 095 | Conforme |
| CA moyen par vendeur | 4 391,48 R$ | 4 391,48 R$ | Conforme |
| Note moyenne des vendeurs | 4,00/5 | 4,00/5 | Conforme |
| Vendeurs à surveiller | 7 | 7 | Conforme |

Le calcul de la satisfaction des vendeurs repose sur les couples distincts vendeur-commande afin d'éviter la duplication des avis.

La règle de surveillance retient les vendeurs ayant au moins 20 commandes distinctes et une note moyenne strictement inférieure à 3/5.

## 8. Validation des requêtes SQL

Le fichier `sql/analyse.sql` contient 36 requêtes réparties selon les quatre axes décisionnels.

| Axe | Requêtes | Nombre | Exécution |
|---|---|---:|---|
| Ventes | Q1 à Q11 | 11 | Réussie |
| Logistique | Q12 à Q19 | 8 | Réussie |
| Satisfaction | Q20 à Q28 | 9 | Réussie |
| Vendeurs | Q29 à Q36 | 8 | Réussie |
| Total | Q1 à Q36 | 36 | Réussie |

Les 36 requêtes ont été exécutées sans erreur selon les tests réalisés par la responsable BI.

La réussite de leur exécution valide leur compatibilité avec le schéma utilisé, mais ne constitue pas à elle seule une preuve d'exactitude de chaque résultat détaillé.

## 9. Tests fonctionnels Power BI

| Test | Résultat déclaré |
|---|---|
| Navigation entre les cinq pages | Réussi |
| Filtrage par année | Réussi |
| Synchronisation des segments | Réussi |
| Actualisation dynamique des KPI | Réussi |
| Interactions entre les graphiques | Réussi |
| Classement des vendeurs | Réussi |
| Affichage des vendeurs à surveiller | Réussi |
| Présentation et lisibilité | Réussi |
| Enregistrement du dashboard | Réussi |

## 10. Difficultés rencontrées et solutions

### 10.1. Risque de double comptage

La présence de plusieurs articles dans une commande peut entraîner une duplication des commandes et des avis.

Solution : utilisation du grain commande, des comptages distincts et des couples vendeur-commande uniques.

### 10.2. Géographie des vendeurs

La distinction entre la localisation des clients et celle des vendeurs nécessite une gestion adaptée des relations du modèle décisionnel.

Solution : utilisation de mesures spécifiques à la géographie des vendeurs.

### 10.3. Identifiants vendeurs trop longs

Les identifiants d'origine rendent les tableaux difficiles à lire.

Solution : création de codes vendeurs courts à partir des clés de substitution.

### 10.4. Classements dynamiques

Le changement du champ d'identification des vendeurs peut modifier le contexte de calcul du classement.

Solution : adaptation des mesures utilisant RANKX et ISINSCOPE.

### 10.5. Contexte temporel

Une comparaison entre SQL et Power BI peut produire des résultats différents lorsque les périodes sélectionnées ne sont pas identiques.

Solution : utilisation du même périmètre temporel lors des comparaisons.

## 11. Bilan de validation

| Contrôle | Résultat |
|---|---|
| Contrôles de volumétrie | 3/3 conformes |
| Requêtes SQL exécutées | 36/36 |
| KPI commerciaux comparés | 3/3 conformes |
| KPI logistiques comparés | 4/4 conformes |
| KPI de satisfaction comparés | 4/4 conformes |
| KPI vendeurs comparés | 4/4 conformes |
| Total des KPI principaux comparés | 15/15 conformes |
| Pages du dashboard réalisées | 5/5 |

La concordance des 15 KPI est établie à la précision affichée dans Power BI.

## 12. Limites de la validation

- Certains indicateurs Power BI utilisent des valeurs arrondies.
- Les comparaisons principales concernent la période globale 2016–2018.
- L'exécution réussie des requêtes SQL ne garantit pas automatiquement leur exactitude métier.
- Les résultats détaillés peuvent nécessiter des contrôles supplémentaires selon les filtres et les dimensions sélectionnés.
- Les données historiques ne permettent pas de généraliser directement les conclusions à la situation actuelle de la marketplace.

## 13. Conclusion

La validation réalisée confirme la cohérence des principaux indicateurs décisionnels entre PostgreSQL et Power BI.

Le tableau de bord couvre les quatre axes d'analyse du projet Olist et propose une restitution interactive des performances commerciales, logistiques et opérationnelles.

Les contrôles réalisés constituent une base de confiance pour l'exploitation décisionnelle du tableau de bord, dans les limites du périmètre testé.