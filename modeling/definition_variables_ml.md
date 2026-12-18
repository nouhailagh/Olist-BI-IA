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

Les données d'apprentissage seront extraites du Data Warehouse PostgreSQL, à partir de dw.fact_commandes et de dw.vue_apprentissage.

Grain : une ligne par commande livrée et notée, identifiée par order_id, dont la chronologie est compatible avec une prédiction avant avis.

## 4. Variable cible

Nom : mecontent.

- 1 : note_client inférieure ou égale à 2.
- 0 : note_client supérieure à 2.
- Note manquante ou invalide : commande exclue de l'apprentissage supervisé.

## 5. Variables explicatives

| Variable | Type | Définition |
|---|---|---|
| delai_livraison | Numérique | Date réelle de livraison moins date d'achat, en jours calendaires |
| retard_livraison | Numérique | Date réelle de livraison moins date estimée, en jours signés |
| prix_total | Numérique | Somme des prix des articles, hors port, en BRL |
| frais_port_total | Numérique | Somme des frais de port, en BRL |
| nb_articles | Numérique | Nombre de lignes article |
| nb_vendeurs | Numérique | Nombre distinct de vendeurs connus |
| categorie_principale | Catégorielle | Catégorie représentant le plus grand CA article dans la commande |
| meme_etat_vendeurs | Booléen | Indique si les vendeurs sont situés dans le même État que le client |
| mode_paiement_principal | Catégorielle | Type du paiement de montant maximal |
| nb_echeances | Numérique | Nombre d'échéances du paiement principal |

Les deux variables de paiement sont candidates. Leur intégration définitive dépend de la justification de leur disponibilité au moment de la livraison.

## 6. Règles d'agrégation

- Une seule ligne par order_id.
- Agrégation séparée des articles et des paiements avant jointure.
- Catégorie principale : catégorie du plus grand CA article ; départage alphabétique en cas d'égalité.
- Paiement principal : paiement de montant maximal ; départage par payment_sequential minimal.
- Nombre d'échéances : valeur associée au paiement principal.
- Même État : vrai si tous les vendeurs connus sont dans l'État du client, faux si au moins un est différent, NULL si indéterminé.
- Dernier avis valide retenu selon les règles du Data Warehouse.
- Les valeurs inconnues ne sont pas systématiquement remplacées par zéro.

## 7. Prévention des fuites de données

La prédiction est réalisée à la livraison.

Sont exclues des variables explicatives :

- La note du client.
- Les commentaires et titres des avis.
- Les dates des avis.
- Les identifiants techniques et métier.
- Toute information disponible uniquement après le moment de prédiction.

Les commandes dont le premier avis est enregistré avant ou à la livraison sont exclues des exemples de prédiction pré-avis.

Les commandes dont la chronologie des avis ne peut pas être vérifiée sont signalées et exclues du périmètre d'apprentissage principal.

## 8. Découpage des données

Le découpage sera chronologique selon livraison_ts.

- Commandes anciennes : apprentissage.
- Commandes récentes : test.
- Les labels d'apprentissage doivent être disponibles à la date de coupure.
- Le prétraitement et le réglage des modèles seront réalisés sans utiliser les données de test.

La date de coupure sera définie après exploration du dataset.

## 9. Évaluation des modèles

Les deux modèles seront comparés sur le même ensemble de test à l'aide des indicateurs suivants :

- Matrice de confusion.
- Précision de la classe mécontent.
- Rappel de la classe mécontent.
- F1-score de la classe mécontent.
- Accuracy comme indicateur complémentaire.
- Importance des variables.
- Premières règles de l'arbre de décision.

Le rappel sera particulièrement étudié afin de limiter les clients mécontents non détectés, tout en tenant compte de la précision et de la capacité d'intervention du service client.

## 10. Réintégration des prédictions

Les résultats seront enregistrés dans dw.score_mecontentement :

- order_id
- probabilite
- classe_predite
- date_calcul

Les scores seront exploités dans la page Power BI « Clients à risque », filtrable par État et catégorie.

## 11. Contrôles avant entraînement

- Unicité de order_id.
- Commandes livrées uniquement.
- Notes valides entre 1 et 5.
- Cible binaire valide.
- Cohérence des dates.
- Absence de fuite de données.
- Analyse des valeurs manquantes.
- Analyse de la distribution des classes.

## 12. État de validation

Définition fonctionnelle et logique des variables réalisée.

La validation physique des tables, des colonnes et de la requête d'extraction reste conditionnée à la création et à l'alimentation du Data Warehouse PostgreSQL.