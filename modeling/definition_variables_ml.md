# Définition des variables Machine Learning

Projet Olist BI & IA — ENSA Tétouan, BDIA — 2026-2027

## 1. Objectif métier

Prédire, dès la livraison d'une commande, le risque de mécontentement du client avant la publication de son avis, afin de permettre une intervention préventive du service client.

## 2. Type de problème

Classification binaire supervisée.

Modèles retenus conformément au cahier des charges :

- Arbre de décision (Decision Tree).
- Forêt aléatoire (Random Forest).

## 3. Source des données et grain

Les données d'apprentissage sont extraites du Data Warehouse PostgreSQL de la base `olist_bi`.

La vue `dw.vue_apprentissage` est construite à partir des tables suivantes :

| Table | Utilisation |
|---|---|
| `dw.fact_commandes` | Informations agrégées des commandes et variable cible |
| `dw.fact_ventes` | Informations relatives aux articles et aux vendeurs |
| `dw.dim_produit` | Catégories des produits |
| `dw.dim_geographie` | Localisation des clients et des vendeurs |
| `staging.orders` | Statuts et dates des commandes |
| `src.reviews` | Vérification de la chronologie des avis |

Grain : une ligne par commande livrée et notée, identifiée par `order_id`, dont la chronologie est compatible avec une prédiction avant avis.

Le script de construction est disponible dans `modeling/vue_apprentissage.sql`.

## 4. Règles de sélection des commandes

Une commande est admissible si :

- Son statut est `delivered`.
- Sa date réelle de livraison est renseignée.
- Sa date d'achat et sa date estimée de livraison sont renseignées.
- Sa livraison est postérieure ou égale à son achat.
- Son délai de livraison est positif ou nul.
- Sa note client est comprise entre 1 et 5.
- Elle ne présente aucune anomalie de dates signalée par le staging.
- Le premier avis renseigné est strictement postérieur à la livraison.
- Aucun de ses avis ne possède une date de réponse manquante.

### Évolution du périmètre

| Étape de sélection | Nombre de commandes |
|---|---:|
| Commandes du Data Warehouse | 99 441 |
| Commandes livrées, notées et disposant d'un délai valide | 95 824 |
| Commandes respectant la chronologie des avis | 91 056 |
| Commandes retenues après exclusion des anomalies de dates restantes | 90 872 |

## 5. Variable cible

Nom : `mecontent`.

Type : entier binaire.

- 1 : note client égale à 1 ou 2.
- 0 : note client égale à 3, 4 ou 5.
- Note manquante ou invalide : commande exclue de l'apprentissage supervisé.

Le dernier avis valide est retenu conformément aux règles du Data Warehouse.

### Distribution finale

| Classe | Nombre de commandes | Pourcentage |
|---|---:|---:|
| 0 — Non mécontent | 82 278 | 90,54 % |
| 1 — Mécontent | 8 594 | 9,46 % |
| Total | 90 872 | 100 % |

Le dataset présente un déséquilibre important des classes. Une accuracy élevée ne suffit donc pas à démontrer la qualité du modèle.

Un classificateur prédisant systématiquement la classe 0 obtiendrait une accuracy globale de 90,54 % sur ce dataset, mais ne détecterait aucun client mécontent.

## 6. Variables explicatives définitives

Huit variables explicatives sont retenues pour la première version des modèles.

| Variable | Type | Définition |
|---|---|---|
| `delai_livraison` | Numérique | Date réelle de livraison moins date d'achat, en jours calendaires |
| `retard_livraison` | Numérique | Date réelle de livraison moins date estimée, en jours calendaires signés |
| `prix_total` | Numérique | Somme des prix des articles, hors port, en BRL |
| `frais_port_total` | Numérique | Somme des frais de port, en BRL |
| `nb_articles` | Numérique | Nombre de lignes article |
| `nb_vendeurs` | Numérique | Nombre distinct de clés vendeurs associées à la commande |
| `categorie_principale` | Catégorielle | Catégorie de l'article ayant la plus grande valeur de vente |
| `meme_etat_vendeurs` | Booléen | Indique si tous les vendeurs sont situés dans le même État que le client |

### Interprétation du retard de livraison

- Valeur négative : livraison en avance.
- Valeur nulle : livraison à la date prévue.
- Valeur positive : livraison en retard.

Le retard signé est recalculé à partir des dates de livraison réelle et estimée afin de conserver l'information relative aux livraisons anticipées.

### Variables de paiement non retenues

Les variables initialement envisagées sont :

- `mode_paiement_principal`.
- `nb_echeances`.

Le paiement principal correspondrait au paiement de montant maximal, avec départage par `payment_sequential` minimal. Le nombre d'échéances serait celui du paiement principal.

Ces variables ne sont pas intégrées dans la première version du dataset ML, car la table des paiements ne contient pas de métadonnée temporelle permettant de vérifier leur disponibilité au moment de la prédiction.

Cette exclusion constitue une mesure conservatrice de prévention des fuites de données.

## 7. Métadonnées

Trois colonnes supplémentaires sont conservées :

| Colonne | Utilisation |
|---|---|
| `order_id` | Identification de la commande et réintégration des prédictions |
| `livraison_ts` | Date et heure de livraison utilisées pour le découpage chronologique |
| `date_disponibilite_cible` | Date maximale de réponse parmi les avis valides, utilisée comme borne conservatrice de disponibilité de la cible |

Ces trois colonnes ne sont pas utilisées comme variables explicatives.

La vue finale contient donc 12 colonnes :

- 8 variables explicatives.
- 1 variable cible.
- 3 métadonnées.

## 8. Règles d'agrégation et Feature Engineering

### Nombre de vendeurs

Le nombre de vendeurs est calculé par comptage distinct des clés vendeurs dans `dw.fact_ventes`, pour chaque commande.

### Catégorie principale

Les articles sont classés selon les critères suivants :

1. Valeur de vente de l'article (`prix × quantite`) décroissante.
2. Catégorie anglaise par ordre alphabétique en cas d'égalité, avec les valeurs NULL en dernier.
3. Identifiant de ligne article croissant en dernier départage.

La catégorie de l'article classé premier est retenue.

### Comparaison géographique

La variable `meme_etat_vendeurs` est définie comme suit :

- `TRUE` : tous les vendeurs sont situés dans le même État que le client et les États sont renseignés.
- `FALSE` : au moins un vendeur est situé dans un État différent de celui du client.
- `NULL` : comparaison indéterminée en l'absence de différence connue et lorsqu'une information géographique est manquante.

### Préservation du grain

Les informations relatives aux vendeurs, aux catégories et à la géographie sont calculées séparément au niveau de la commande avant leur jointure avec les commandes admissibles.

Cette méthode évite la multiplication des lignes lors des jointures.

## 9. Analyse descriptive du dataset

### Variables numériques

| Variable | Minimum | Maximum | Moyenne |
|---|---:|---:|---:|
| `delai_livraison` | 0 | 70 | 11,20 |
| `retard_livraison` | -147 | 42 | -13,17 |
| `prix_total` | 0,85 | 13 440,00 | 136,10 |
| `frais_port_total` | 0,00 | 1 794,96 | 22,62 |
| `nb_articles` | 1 | 20 | 1,14 |
| `nb_vendeurs` | 1 | 5 | 1,01 |

Les valeurs extrêmes ne sont pas automatiquement supprimées, car elles peuvent correspondre à des situations métier réelles.

### Catégorie principale

- Nombre de modalités distinctes : 74.
- Catégorie `Unknown` : 1 270 commandes, soit 1,40 %.
- Présence de catégories faiblement représentées.

La catégorie `Unknown` sera conservée comme modalité distincte.

### Comparaison géographique

| Valeur | Nombre de commandes | Pourcentage |
|---|---:|---:|
| FALSE | 57 540 | 63,32 % |
| TRUE | 33 332 | 36,68 % |

La dimension géographique contient les 27 codes des unités fédératives brésiliennes, sans modalité d'État inconnue observée.

### Période temporelle

- Première livraison : 11 octobre 2016 à 13:46:32.
- Dernière livraison : 17 septembre 2018 à 13:49:04.

## 10. Prévention des fuites de données

La prédiction est réalisée au moment de la livraison.

Sont exclues des variables explicatives :

- La note du client.
- Les commentaires et titres des avis.
- Les dates des avis.
- Les identifiants techniques et métier.
- La date de disponibilité de la cible.
- Les variables de paiement non vérifiables temporellement.
- Toute information disponible uniquement après le moment de prédiction.

Les commandes dont le premier avis est enregistré avant ou à la livraison sont exclues.

Les commandes dont la chronologie des avis ne peut pas être vérifiée sont également exclues.

La validation SQL confirme l'absence d'anomalies dans la chronologie des avis des commandes retenues. La prévention des fuites de données doit être poursuivie pendant le découpage, le preprocessing et l'entraînement.

## 11. Découpage des données

Le découpage sera chronologique selon `livraison_ts`.

- Commandes anciennes : apprentissage.
- Commandes récentes : test.
- Les labels d'apprentissage doivent être disponibles avant la date de coupure.
- Les commandes partageant une même date et heure de livraison ne doivent pas être réparties arbitrairement entre les ensembles.
- Une validation chronologique interne sera utilisée pour le réglage des modèles.
- L'ensemble de test sera réservé à l'évaluation finale.

La date de coupure et les proportions définitives seront déterminées pendant la phase Python.

## 12. Stratégie de preprocessing

Le preprocessing sera réalisé avec Python, Pandas et Scikit-learn.

Traitements prévus :

- Extraction des données depuis PostgreSQL.
- Vérification des types de données.
- Séparation des variables explicatives, de la cible et des métadonnées.
- Découpage chronologique.
- Conservation de la modalité `Unknown`.
- One-Hot Encoding de `categorie_principale`.
- Gestion des catégories non rencontrées pendant l'apprentissage avec `handle_unknown="ignore"`.
- Conversion de la variable booléenne en 0 et 1.
- Conservation initiale des catégories rares.
- Ajustement des transformations uniquement sur les données d'apprentissage.

La normalisation des variables numériques n'est pas nécessaire pour les modèles fondés sur les arbres retenus dans ce projet.

Le dataset actuel ne contient aucune valeur NULL. Une stratégie de gestion des valeurs manquantes devra néanmoins être prévue pour les futures données de prédiction.

## 13. Gestion du déséquilibre des classes

La classe mécontent représente 9,46 % du dataset global.

Les deux modèles seront étudiés avec :

- Une configuration sans pondération particulière des classes.
- Une configuration utilisant `class_weight="balanced"`.

Les configurations seront comparées sur les données de validation, sans utiliser l'ensemble de test pour sélectionner les paramètres.

Aucun rééquilibrage artificiel n'est appliqué à ce stade.

## 14. Évaluation des modèles

Les deux modèles seront comparés sur le même ensemble de test à l'aide des indicateurs suivants :

- Matrice de confusion.
- Précision de la classe mécontent.
- Rappel de la classe mécontent.
- F1-score de la classe mécontent.
- Accuracy comme indicateur complémentaire.
- Importance des variables.
- Premières règles de l'arbre de décision.

Le rappel sera particulièrement étudié afin de limiter les clients mécontents non détectés, tout en tenant compte de la précision et de la capacité d'intervention du service client.

## 15. Réintégration des prédictions

Les résultats seront enregistrés dans `dw.score_mecontentement`.

Structure prévue :

| Colonne | Description |
|---|---|
| `order_id` | Identifiant de la commande |
| `probabilite` | Probabilité estimée de mécontentement |
| `classe_predite` | Classe prédite par le modèle |
| `date_calcul` | Date et heure de génération du score |

Les scores seront exploités dans la page Power BI « Clients à risque », filtrable par État et catégorie.

Une extraction dédiée à la prédiction devra être construite pour les commandes livrées sans avis, en réutilisant les mêmes règles de Feature Engineering.

La vue `dw.vue_apprentissage` est réservée à l'apprentissage supervisé et à l'évaluation, car elle nécessite une cible connue.

## 16. Résultats des contrôles SQL

| Contrôle | Résultat | Statut |
|---|---|---|
| Structure de la vue | 12 colonnes | Validé |
| Nombre de commandes | 90 872 | Validé |
| Unicité de `order_id` | 0 doublon | Validé |
| Identifiants manquants | 0 | Validé |
| Valeurs NULL | 0 | Validé |
| Délais négatifs | 0 | Validé |
| Prix négatifs | 0 | Validé |
| Frais de transport négatifs | 0 | Validé |
| Nombre d'articles invalide | 0 | Validé |
| Nombre de vendeurs invalide | 0 | Validé |
| Nombre de vendeurs supérieur au nombre d'articles | 0 | Validé |
| Catégories distinctes | 74 | Validé |
| Catégories inconnues | 1 270, conservées | Validé |
| Cible disponible avant ou à la livraison | 0 | Validé |
| Avis donné avant ou à la livraison | 0 | Validé |
| Chronologie incertaine | 0 | Validé |
| Distribution de la cible | 82 278 / 8 594 | Validé |

## 17. Limites du dataset

- Déséquilibre important des classes.
- Présence de catégories inconnues et rares.
- Absence de métadonnées temporelles pour les paiements.
- Exclusion des commandes non livrées, non notées ou présentant une chronologie incompatible.
- Risque de biais de sélection lié à l'utilisation exclusive des commandes livrées et notées admissibles.
- Données historiques couvrant la période 2016-2018.

Les performances obtenues sur ce périmètre ne garantissent pas automatiquement les mêmes performances sur l'ensemble des futures commandes.

## 18. État de validation

Date de validation SQL : 20 décembre 2026.

| Phase | Statut |
|---|---|
| Définition fonctionnelle des variables | Terminée |
| Validation physique du Data Warehouse | Terminée |
| Feature Engineering SQL | Terminé |
| Création de `dw.vue_apprentissage` | Terminée |
| Validation du dataset d'apprentissage | Terminée |
| Extraction Python | À réaliser |
| Preprocessing | À réaliser |
| Decision Tree | À réaliser |
| Random Forest | À réaliser |
| Évaluation comparative | À réaliser |
| Intégration PostgreSQL et Power BI | À réaliser |

Le dataset SQL est validé pour commencer la phase d'extraction et de preprocessing Python.