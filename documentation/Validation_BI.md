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

## 14. Validation de l'intégration du Machine Learning

Date de validation complémentaire : 23 décembre 2026.

### 14.1. Environnement final de validation

| Composant | Configuration |
|---|---|
| Serveur PostgreSQL | localhost:5432 |
| Base de données finale | olist_bi_final |
| Schéma | dw |
| Administration | pgAdmin 4 |
| Visualisation | Power BI Desktop |
| Mode de connexion | Import |
| Modèle ML | Decision Tree |
| Nombre de pages du dashboard | 7 |

La base finale intègre les données décisionnelles initiales
ainsi que les résultats du Machine Learning.

### 14.2. Validation des sources ML

| Objet PostgreSQL | Nombre de lignes |
|---|---:|
| dw.score_mecontentement | 96 282 |
| dw.vue_evaluation_ml | 18 175 |

Les deux objets sont importés dans Power BI et associés
à la table fact_commandes par le champ order_id.

La table de scoring contient les prédictions des commandes
analysées, tandis que la vue d'évaluation concerne
uniquement l'ensemble de test.

### 14.3. Validation des indicateurs prédictifs

| Indicateur | PostgreSQL | Power BI | Résultat |
|---|---:|---:|---|
| Commandes analysées | 96 282 | 96 282 | Conforme |
| Commandes avec alerte | 22 343 | 22 343 | Conforme |
| Commandes sans alerte | 73 939 | 73 939 | Conforme |
| Taux d'alertes | 23,21 % | 23,21 % | Conforme |

Contrôle de cohérence :

22 343 + 73 939 = 96 282 commandes.

Le taux d'alertes est calculé en divisant le nombre de
commandes avec alerte par le nombre de commandes analysées.

### 14.4. Validation de la matrice de confusion

| Classe réelle / Classe prédite | Non mécontent | Mécontent |
|---|---:|---:|
| Non mécontent | 14 758 | 1 857 |
| Mécontent | 1 069 | 491 |

| Indicateur | PostgreSQL | Power BI | Résultat |
|---|---:|---:|---|
| Vrais négatifs | 14 758 | 14 758 | Conforme |
| Faux positifs | 1 857 | 1 857 | Conforme |
| Faux négatifs | 1 069 | 1 069 | Conforme |
| Vrais positifs | 491 | 491 | Conforme |
| Total | 18 175 | 18 175 | Conforme |

Les quatre catégories de la matrice de confusion
correspondent aux résultats de l'évaluation du modèle.

### 14.5. Validation des métriques ML

| Métrique | Référence ML | Power BI | Résultat |
|---|---:|---:|---|
| Accuracy | 83,90 % | 83,90 % | Conforme |
| Précision | 20,91 % | 20,91 % | Conforme |
| Recall | 31,47 % | 31,47 % | Conforme |
| F1-score | 25,13 % | 25,13 % | Conforme |
| ROC AUC | 0,6251 | 0,6251 | Conforme à la référence |
| Commandes testées | 18 175 | 18 175 | Conforme |

Les métriques Accuracy, Précision, Recall et F1-score
sont calculées à partir des données d'évaluation.

Le ROC AUC est une valeur fixe issue des résultats
de la partie Machine Learning. Sa concordance constitue
un contrôle de restitution et non un recalcul indépendant.

### 14.6. Tests fonctionnels du dashboard final

| Test | Résultat déclaré |
|---|---|
| Connexion à la base olist_bi_final | Réussi |
| Importation des sources ML | Réussi |
| Affichage des KPI prédictifs | Réussi |
| Affichage de la répartition des alertes | Réussi |
| Évolution mensuelle du taux d'alertes | Réussi |
| Analyse des alertes selon les retards | Réussi |
| Filtrage par année de l'analyse prédictive | Réussi |
| Affichage de la matrice de confusion | Réussi |
| Comparaison graphique des métriques ML | Réussi |
| Conservation des métriques sur l'ensemble de test | Réussi |
| Navigation entre les sept pages | Réussi |
| Actualisation des données | Réussi |
| Enregistrement du dashboard final | Réussi |

### 14.7. Difficultés rencontrées et solutions

#### Changement de la source PostgreSQL

Problème : la base initiale ne contenait pas les résultats ML.

Solution : restauration de la base finale dans olist_bi_final
et modification de la source de données Power BI.

#### Affichage abrégé des indicateurs

Problème : Power BI affichait certains nombres de commandes
en milliers avec le suffixe K.

Solution : utilisation de mesures DAX formatées pour les
cartes KPI et conservation de mesures numériques pour
les graphiques nécessitant des calculs.

#### Filtrage des performances ML

Problème : les interactions entre les visuels pouvaient
modifier le contexte de calcul des métriques.

Solution : suppression du segment temporel de la page
Performance ML et désactivation des interactions concernées.

### 14.8. Limites de la validation ML

- La conformité entre PostgreSQL et Power BI ne garantit
  pas la qualité prédictive du modèle.
- La précision de 20,91 % indique une proportion importante
  de fausses alertes.
- Le rappel de 31,47 % indique que de nombreux clients
  réellement mécontents ne sont pas détectés.
- Le ROC AUC de 0,6251 traduit une capacité de discrimination
  modeste.
- Le déséquilibre des classes limite l'interprétation
  de l'Accuracy.
- Un classificateur prédisant systématiquement la classe
  non mécontent obtiendrait environ 91,42 % d'Accuracy
  sur cet ensemble de test.
- Les scores ne constituent pas des probabilités calibrées.
- Les alertes nécessitent une validation humaine.
- La valeur fixe du ROC AUC doit être mise à jour
  en cas de réentraînement du modèle.

## 15. Bilan final de la validation BI et ML

| Contrôle | Résultat |
|---|---|
| Requêtes SQL de la validation BI initiale | 36/36 exécutées |
| KPI BI initialement comparés | 15/15 conformes |
| KPI prédictifs comparés | 4/4 conformes |
| Catégories de la matrice de confusion | 4/4 conformes |
| Indicateurs de performance ML | 6/6 conformes à la référence |
| Pages du dashboard final | 7/7 réalisées |

Le tableau de bord final comporte sept pages :

1. Vue d'ensemble.
2. Ventes.
3. Logistique.
4. Satisfaction.
5. Vendeurs.
6. Analyse prédictive.
7. Performance ML.

L'intégration du Machine Learning complète les analyses
descriptives par une analyse prédictive du mécontentement
client et une restitution des performances du modèle.

Les résultats obtenus permettent de disposer d'un outil
d'aide à la décision associant Business Intelligence
et Machine Learning, dans les limites du modèle
et du périmètre de validation.
