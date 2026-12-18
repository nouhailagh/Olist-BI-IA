# Définition des KPI et axes d'analyse

## Projet Olist BI & IA
ENSA Tétouan — Filière BDIA

## 1. Objectif

L'objectif est de construire un système décisionnel
permettant d'analyser les performances commerciales,
logistiques et la satisfaction des clients de la
marketplace Olist.

## 2. Performance commerciale

| KPI | Formule | Unité |
|---|---|---|
| Chiffre d'affaires | Somme des prix des articles | BRL |
| Nombre de commandes | Nombre distinct de commandes | Nombre |
| Panier moyen | CA / Nombre de commandes | BRL |
| Croissance mensuelle | (CA actuel - CA précédent) / CA précédent * 100 | % |
| Part du CA par catégorie | CA catégorie / CA total * 100 | % |

Axes d'analyse :
- Date : année, trimestre, mois.
- Produit et catégorie.
- État du client.
- Vendeur.

## 3. Performance logistique

| KPI | Formule | Unité |
|---|---|---|
| Délai de livraison | Date de livraison - Date d'achat | Jours |
| Délai moyen | Somme des délais / Nombre de commandes livrées | Jours |
| Retard de livraison | Date de livraison - Date estimée | Jours |
| Taux de retard | Commandes en retard / Commandes livrées * 100 | % |
| Frais de livraison | Somme des frais de port | BRL |

Axes d'analyse :
- Date.
- État du client.
- Vendeur.
- Catégorie de produit.

## 4. Satisfaction des clients

| KPI | Formule | Unité |
|---|---|---|
| Note moyenne | Somme des notes / Nombre de commandes notées | Note sur 5 |
| Taux de mécontentement | Commandes avec note <= 2 / Commandes notées * 100 | % |
| Satisfaction sans retard | Note moyenne des commandes livrées à temps | Note sur 5 |
| Satisfaction avec retard | Note moyenne des commandes livrées en retard | Note sur 5 |

Axes d'analyse :
- Retard de livraison.
- État du client.
- Catégorie.
- Vendeur.
- Date.

## 5. Performance des vendeurs

| KPI | Formule ou définition |
|---|---|
| CA par vendeur | Somme des prix des articles du vendeur |
| Nombre de commandes | Nombre distinct de commandes par vendeur |
| Note moyenne | Moyenne des notes des commandes du vendeur |
| Classement | Rang selon le CA dans chaque État du vendeur |
| Vendeurs à surveiller | Au moins 20 commandes et note moyenne < 3 |

Axes d'analyse :
- Vendeur.
- État du vendeur.
- Catégorie de produit.
- Date.

## 6. Intelligence artificielle

| Indicateur | Description |
|---|---|
| Probabilité de mécontentement | Probabilité prédite par le modèle |
| Nombre de commandes à risque | Nombre de commandes classées à risque |
| Précision | TP / (TP + FP) |
| Rappel | TP / (TP + FN) |
| F1-score | 2 * Précision * Rappel / (Précision + Rappel) |

Variable cible :
- 1 : client mécontent, note <= 2.
- 0 : client non mécontent, note > 2.

## 7. Classification des mesures

| Mesure | Type |
|---|---|
| Prix des articles | Additive |
| Frais de livraison | Additive |
| Délai de livraison | Non additive |
| Retard de livraison | Non additive |
| Note client | Non additive |
| Panier moyen | Non additive |
| Taux de retard | Non additive |
| Croissance mensuelle | Non additive |

## 8. Règles de calcul

- Le chiffre d'affaires est exprimé en BRL.
- Le CA exclut les frais de livraison.
- Le périmètre des statuts inclus dans le CA doit
  être validé par l'équipe.
- Les commandes sont comptées sans doublons.
- Les délais sont calculés sur les commandes livrées.
- Le retard est positif lorsque la livraison réelle
  dépasse la date estimée.
- Les notes manquantes sont exclues des moyennes.
- Un seul avis est retenu par commande.
- Les délais et notes ne doivent pas être comptés
  plusieurs fois pour une commande multi-articles.
- Les ratios sont calculés à partir des totaux,
  et non par une moyenne des ratios.
- Une division par zéro retourne une valeur NULL.

## 9. Exploitation des KPI

Les KPI seront calculés dans PostgreSQL après
l'alimentation du Data Warehouse, puis visualisés
dans Power BI.

Les cibles et seuils d'alerte seront définis
et justifiés après l'analyse des données.