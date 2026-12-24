# Documentation des mesures DAX — Olist BI

## 1. Introduction

Les mesures DAX permettent de calculer dynamiquement les indicateurs décisionnels du tableau de bord Power BI en fonction du contexte de filtrage.

Les mesures sont centralisées dans une table dédiée nommée `Mesures`.

## 2. Mesures commerciales

### 2.1. Chiffre d'affaires

```dax
Chiffre d'affaires =
SUM(fact_commandes[montant_ventes])
```

Le chiffre d'affaires brut correspond au montant des ventes hors frais de transport.

Pour les analyses par produit et vendeur, le calcul doit s'appuyer sur la table `fact_ventes`, afin de respecter le grain article.

### 2.2. Nombre de commandes

```dax
Nombre de commandes =
DISTINCTCOUNT(fact_commandes[order_id])
```

### 2.3. Panier moyen commercial

```dax
Panier moyen =
DIVIDE(
    [Chiffre d'affaires],
    CALCULATE(
        [Nombre de commandes],
        fact_commandes[nombre_articles] > 0
    )
)
```

### 2.4. Chiffre d'affaires du mois précédent

```dax
CA mois précédent =
CALCULATE(
    [Chiffre d'affaires],
    DATEADD(dim_date[date_complete], -1, MONTH)
)
```

### 2.5. Croissance mensuelle

```dax
Croissance mensuelle =
DIVIDE(
    [Chiffre d'affaires] - [CA mois précédent],
    [CA mois précédent]
)
```

Cette formule représente la définition générale de la croissance mensuelle. La carte KPI doit utiliser un mois de référence pertinent et éviter de comparer un mois incomplet à un mois complet.

## 3. Mesures logistiques

### 3.1. Commandes livrées

```dax
Commandes livrées =
CALCULATE(
    [Nombre de commandes],
    dim_statut[libelle_statut] = "Livrée"
)
```

### 3.2. Délai moyen de livraison

```dax
Délai moyen de livraison =
CALCULATE(
    AVERAGE(fact_commandes[delivery_days]),
    dim_statut[libelle_statut] = "Livrée"
)
```

### 3.3. Commandes en retard

```dax
Commandes en retard =
CALCULATE(
    [Nombre de commandes],
    dim_statut[libelle_statut] = "Livrée",
    fact_commandes[delay_days] > 0
)
```

### 3.4. Taux de retard

```dax
Taux de retard =
DIVIDE(
    [Commandes en retard],
    CALCULATE(
        COUNT(fact_commandes[delay_days]),
        dim_statut[libelle_statut] = "Livrée"
    )
)
```

### 3.5. Frais moyens de transport

```dax
Frais moyens de transport =
AVERAGE(fact_commandes[frais_transport])
```

Le périmètre des commandes dépend des filtres appliqués au visuel.

## 4. Mesures de satisfaction

### 4.1. Note moyenne

```dax
Note moyenne =
AVERAGE(fact_commandes[review_score])
```

### 4.2. Commandes évaluées

```dax
Commandes évaluées =
COUNT(fact_commandes[review_score])
```

### 4.3. Taux d'insatisfaction

```dax
Taux d'insatisfaction =
DIVIDE(
    CALCULATE(
        [Commandes évaluées],
        fact_commandes[review_score] <= 2
    ),
    [Commandes évaluées]
)
```

### 4.4. Taux de satisfaction

```dax
Taux de satisfaction =
DIVIDE(
    CALCULATE(
        [Commandes évaluées],
        fact_commandes[review_score] >= 4
    ),
    [Commandes évaluées]
)
```

Les commandes sans avis sont exclues du dénominateur.

## 5. Mesures relatives aux vendeurs

### 5.1. Nombre de vendeurs actifs

```dax
Nombre de vendeurs actifs =
DISTINCTCOUNTNOBLANK(fact_ventes[vendeur_key])
```

### 5.2. Chiffre d'affaires moyen par vendeur

```dax
CA moyen par vendeur =
DIVIDE(
    [Chiffre d'affaires],
    [Nombre de vendeurs actifs]
)
```

### 5.3. Nombre de commandes par vendeur

```dax
Nombre de commandes vendeur =
DISTINCTCOUNT(fact_ventes[order_id])
```

### 5.4. Note moyenne par vendeur

```dax
Note moyenne vendeur =
CALCULATE(
    [Note moyenne],
    TREATAS(
        VALUES(fact_ventes[order_id]),
        fact_commandes[order_id]
    )
)
```

La fonction `TREATAS` permet de transmettre le contexte des commandes associées au vendeur vers la table `fact_commandes`, sans dupliquer les avis.

### 5.5. Note moyenne des vendeurs

```dax
Note moyenne des vendeurs =
AVERAGEX(
    VALUES(fact_ventes[vendeur_key]),
    [Note moyenne vendeur]
)
```

Chaque vendeur disposant d'une note reçoit le même poids dans cette moyenne.

### 5.6. Vendeurs à surveiller

```dax
Vendeurs à surveiller =
COUNTROWS(
    FILTER(
        VALUES(fact_ventes[vendeur_key]),
        [Nombre de commandes vendeur] >= 20
            && NOT ISBLANK([Note moyenne vendeur])
            && [Note moyenne vendeur] < 3
    )
) + 0
```

### 5.7. Chiffre d'affaires par État du vendeur

```dax
CA par Etat vendeur =
CALCULATE(
    [Chiffre d'affaires],
    USERELATIONSHIP(
        fact_ventes[geographie_vendeur_key],
        dim_geographie[geographie_key]
    )
)
```

Cette mesure nécessite une mesure de chiffre d'affaires compatible avec le grain article et la relation géographique des vendeurs.

### 5.8. Nombre de commandes vendeur par État

```dax
Commandes vendeur par Etat =
CALCULATE(
    [Nombre de commandes vendeur],
    USERELATIONSHIP(
        fact_ventes[geographie_vendeur_key],
        dim_geographie[geographie_key]
    )
)
```

### 5.9. Note moyenne vendeur par État

```dax
Note vendeur par Etat =
CALCULATE(
    [Note moyenne vendeur],
    USERELATIONSHIP(
        fact_ventes[geographie_vendeur_key],
        dim_geographie[geographie_key]
    ),
    CROSSFILTER(
        dim_geographie[geographie_key],
        fact_commandes[geographie_client_key],
        NONE
    )
)
```

### 5.10. Classement des vendeurs par État

```dax
Rang vendeur par Etat =
VAR CAActuel = [CA par Etat vendeur]
RETURN
IF(
    ISINSCOPE(dim_vendeur[Code vendeur])
        && NOT ISBLANK(CAActuel),
    RANKX(
        FILTER(
            ALLSELECTED(dim_vendeur[Code vendeur]),
            NOT ISBLANK([CA par Etat vendeur])
        ),
        [CA par Etat vendeur],
        CAActuel,
        DESC,
        SKIP
    ),
    BLANK()
)
```

Le classement est effectué selon le chiffre d'affaires décroissant dans chaque État.

## 6. Colonnes calculées

### 6.1. Statut de livraison

```dax
Statut livraison client =
SWITCH(
    TRUE(),
    ISBLANK(fact_commandes[delay_days]), BLANK(),
    fact_commandes[delay_days] > 0, "En retard",
    "À temps"
)
```

### 6.2. Tranches de retard

```dax
Tranche retard =
SWITCH(
    TRUE(),
    ISBLANK(fact_commandes[delay_days]), BLANK(),
    fact_commandes[delay_days] <= 0, "À temps",
    fact_commandes[delay_days] <= 3, "1-3 jours",
    fact_commandes[delay_days] <= 7, "4-7 jours",
    "Plus de 7 jours"
)
```

### 6.3. Ordre des tranches de retard

```dax
Ordre tranche retard =
SWITCH(
    TRUE(),
    ISBLANK(fact_commandes[delay_days]), BLANK(),
    fact_commandes[delay_days] <= 0, 1,
    fact_commandes[delay_days] <= 3, 2,
    fact_commandes[delay_days] <= 7, 3,
    4
)
```

### 6.4. Code vendeur

```dax
Code vendeur =
"V" & FORMAT(dim_vendeur[vendeur_key], "0000")
```

Cette colonne améliore la lisibilité des graphiques et tableaux tout en conservant les identifiants originaux.

## 7. Mesures d'affichage

Les mesures d'affichage permettent de contrôler la présentation des valeurs dans les cartes KPI.

```dax
Nombre de vendeurs affichage =
FORMAT([Nombre de vendeurs actifs], "#,##0")
```

```dax
CA moyen vendeur affichage =
FORMAT([CA moyen par vendeur], "#,##0.00") & " R$"
```

```dax
Note vendeurs affichage =
FORMAT([Note moyenne des vendeurs], "0.00") & " / 5"
```

Les mesures numériques originales sont conservées pour les calculs, les tris et les graphiques. Les mesures utilisant `FORMAT` sont réservées à l'affichage.

## 8. Bonnes pratiques

- Utiliser `DISTINCTCOUNT` pour éviter les doubles comptages.
- Utiliser `DIVIDE` pour gérer les divisions par zéro.
- Exclure les valeurs manquantes lorsque les indicateurs nécessitent des données évaluables.
- Respecter le grain des tables de faits.
- Distinguer la géographie des clients de celle des vendeurs.
- Préserver le contexte de filtrage temporel.
- Comparer les résultats DAX aux requêtes SQL de référence.

## 9. Validation

Les principaux indicateurs ont été comparés aux résultats PostgreSQL.

Les formules présentées constituent une documentation de référence. Leur version définitive doit correspondre aux mesures effectivement enregistrées dans le fichier Power BI.

## 10. Mesures relatives à l'analyse prédictive

Les mesures suivantes exploitent la table `dw score_mecontentement`, importée depuis PostgreSQL.

### 10.1. Commandes analysées

```dax
Commandes analysées =
FORMAT(
    COUNTROWS('dw score_mecontentement'),
    "#,##0",
    "fr-FR"
)
```

### 10.2. Commandes avec alerte

```dax
Commandes avec alerte =
FORMAT(
    CALCULATE(
        COUNTROWS('dw score_mecontentement'),
        'dw score_mecontentement'[classe_predite] = 1
    ),
    "#,##0",
    "fr-FR"
)
```

### 10.3. Commandes sans alerte

```dax
Commandes sans alerte =
FORMAT(
    CALCULATE(
        COUNTROWS('dw score_mecontentement'),
        'dw score_mecontentement'[classe_predite] = 0
    ),
    "#,##0",
    "fr-FR"
)
```

### 10.4. Taux d'alertes pour les graphiques

```dax
Taux alertes graphique =
DIVIDE(
    CALCULATE(
        COUNTROWS('dw score_mecontentement'),
        'dw score_mecontentement'[classe_predite] = 1
    ),
    COUNTROWS('dw score_mecontentement'),
    0
)
```

Cette mesure numérique est utilisée dans les graphiques
temporels et les analyses relatives aux retards de livraison.

### 10.5. Taux d'alertes pour l'affichage

La carte KPI utilise une mesure formatée en pourcentage
avec deux décimales.

Les mesures utilisant FORMAT retournent du texte et sont
réservées à l'affichage dans les cartes KPI.

### 10.6. Colonne calculée : statut d'alerte

```dax
Statut alerte =
IF(
    'dw score_mecontentement'[classe_predite] = 1,
    "Avec alerte",
    "Sans alerte"
)
```

Cette colonne permet de représenter la répartition des
commandes dans le graphique en anneau.

### 10.7. Résultats de référence

| Indicateur | Valeur |
|---|---:|
| Commandes analysées | 96 282 |
| Commandes avec alerte | 22 343 |
| Commandes sans alerte | 73 939 |
| Taux d'alertes | 23,21 % |

## 11. Mesures relatives à la performance ML

Les mesures exploitent la table `dw vue_evaluation_ml`,
qui contient uniquement les commandes de l'ensemble de test.

### 11.1. Commandes testées

```dax
Commandes testées =
FORMAT(
    COUNTROWS('dw vue_evaluation_ml'),
    "#,##0",
    "fr-FR"
)
```

### 11.2. Vrais positifs

```dax
Vrais positifs =
FORMAT(
    CALCULATE(
        COUNTROWS('dw vue_evaluation_ml'),
        'dw vue_evaluation_ml'[classe_reelle] = 1,
        'dw vue_evaluation_ml'[classe_predite] = 1
    ),
    "#,##0",
    "fr-FR"
)
```

### 11.3. Vrais négatifs

```dax
Vrais négatifs =
FORMAT(
    CALCULATE(
        COUNTROWS('dw vue_evaluation_ml'),
        'dw vue_evaluation_ml'[classe_reelle] = 0,
        'dw vue_evaluation_ml'[classe_predite] = 0
    ),
    "#,##0",
    "fr-FR"
)
```

### 11.4. Faux positifs

```dax
Faux positifs =
FORMAT(
    CALCULATE(
        COUNTROWS('dw vue_evaluation_ml'),
        'dw vue_evaluation_ml'[classe_reelle] = 0,
        'dw vue_evaluation_ml'[classe_predite] = 1
    ),
    "#,##0",
    "fr-FR"
)
```

### 11.5. Faux négatifs

```dax
Faux négatifs =
FORMAT(
    CALCULATE(
        COUNTROWS('dw vue_evaluation_ml'),
        'dw vue_evaluation_ml'[classe_reelle] = 1,
        'dw vue_evaluation_ml'[classe_predite] = 0
    ),
    "#,##0",
    "fr-FR"
)
```

### 11.6. Accuracy ML

L'Accuracy représente la proportion de prédictions correctes.

Formule : (VP + VN) / (VP + VN + FP + FN)

Résultat : 83,90 %.

### 11.7. Precision ML

La précision représente la proportion de vrais positifs
parmi les commandes prédites positives.

Formule : VP / (VP + FP)

Résultat : 20,91 %.

### 11.8. Recall ML

Le rappel représente la proportion de clients réellement
mécontents correctement détectés par le modèle.

Formule : VP / (VP + FN)

Résultat : 31,47 %.

### 11.9. F1 Score ML

```dax
F1 Score ML =
DIVIDE(
    2 * [Precision ML] * [Recall ML],
    [Precision ML] + [Recall ML],
    0
)
```

Résultat : 25,13 %.

### 11.10. ROC AUC ML

```dax
ROC AUC ML = 0.6251
```

Cette valeur provient de l'évaluation du modèle Decision
Tree réalisée dans la partie Machine Learning.

Il s'agit d'une valeur fixe qui doit être actualisée
en cas de réentraînement du modèle.

### 11.11. Colonnes calculées pour la matrice de confusion

```dax
Classe réelle client =
IF(
    'dw vue_evaluation_ml'[classe_reelle] = 1,
    "Mécontent",
    "Non mécontent"
)
```

```dax
Classe prédite client =
IF(
    'dw vue_evaluation_ml'[classe_predite] = 1,
    "Mécontent",
    "Non mécontent"
)
```

### 11.12. Mise en forme de la matrice de confusion

La mesure `Couleur matrice ML` utilise SELECTEDVALUE
pour comparer les classes réelles et prédites.

- Bleu : prédiction correcte.
- Rouge : prédiction incorrecte.

### 11.13. Table de comparaison des métriques

```dax
Metriques ML =
DATATABLE(
    "Metrique", STRING,
    "Ordre", INTEGER,
    {
        {"Accuracy", 1},
        {"Précision", 2},
        {"Recall", 3},
        {"F1-score", 4}
    }
)
```

Cette table est indépendante des autres tables du modèle.

### 11.14. Mesure dynamique de comparaison

```dax
Valeur metrique ML =
SWITCH(
    SELECTEDVALUE('Metriques ML'[Metrique]),
    "Accuracy", [Accuracy ML],
    "Précision", [Precision ML],
    "Recall", [Recall ML],
    "F1-score", [F1 Score ML]
)
```

Cette mesure permet de comparer les quatre métriques
dans un même graphique.

### 11.15. Résultats de référence

| Indicateur | Valeur |
|---|---:|
| Commandes testées | 18 175 |
| Vrais positifs | 491 |
| Vrais négatifs | 14 758 |
| Faux positifs | 1 857 |
| Faux négatifs | 1 069 |
| Accuracy | 83,90 % |
| Précision | 20,91 % |
| Recall | 31,47 % |
| F1-score | 25,13 % |
| ROC AUC | 0,6251 |
