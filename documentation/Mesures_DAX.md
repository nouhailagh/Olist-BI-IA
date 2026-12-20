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