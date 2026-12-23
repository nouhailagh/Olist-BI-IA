# Rapport de qualité des données — Olist BI & IA

**Responsable :** Insaf — Data Engineering

## 1. Objectif

Ce rapport présente les anomalies identifiées dans les données sources, les transformations appliquées et les contrôles réalisés afin de garantir la fiabilité des données utilisées pour la Business Intelligence et le Machine Learning.

## 2. Dimensions de la qualité des données

Les contrôles portent sur les dimensions suivantes :

| Dimension | Objectif |
|---|---|
| Complétude | Identifier les valeurs manquantes |
| Unicité | Détecter les doublons |
| Validité | Vérifier les domaines de valeurs |
| Cohérence | Vérifier la logique des données |
| Intégrité | Contrôler les relations entre les tables |
| Exactitude | Vérifier les montants et les calculs |

## 3. Anomalies identifiées

| Anomalie | Volume observé |
|---|---:|
| Commandes sans date de livraison réelle | 2 965 |
| Produits sans catégorie | 610 |
| Commandes associées à plusieurs avis | 547 |
| Doublons géographiques exacts | 261 831 |
| Catégories sans traduction | 13 |
| Écarts financiers supérieurs à 0,01 R$ | 303 |
| Commandes non comparables lors du contrôle financier | 776 |

Ces résultats correspondent aux contrôles réalisés pendant l'exploration et la préparation des données.

## 4. Règles de traitement

### 4.1. Valeurs manquantes

Les dates de livraison manquantes ne sont pas remplacées par des dates artificielles.

Une date manquante peut correspondre à une commande non livrée, annulée ou à une information indisponible.

Les produits sans catégorie sont conservés afin de ne pas perdre les ventes associées.

### 4.2. Doublons des avis clients

Certaines commandes possèdent plusieurs avis.

Une règle de sélection permet de conserver un seul avis par commande dans le schéma staging.

Cette transformation évite la multiplication des lignes lors du chargement de la table fact_commandes.

### 4.3. Données géographiques

Les données géographiques contiennent des répétitions et plusieurs coordonnées pour un même préfixe postal.

Une agrégation par code postal permet de réduire la redondance et de faciliter les jointures.

### 4.4. Paiements

Une commande peut être associée à plusieurs paiements.

Les paiements sont agrégés par commande afin de calculer :

- Le montant total payé.
- Le nombre de paiements.
- Le nombre maximal de mensualités.
- Les types de paiement.

### 4.5. Catégories de produits

La table de traduction permet d'associer les catégories portugaises à leurs équivalents anglais.

Les produits sans traduction sont conservés afin de préserver l'intégrité des données.

### 4.6. Cohérence temporelle

Les contrôles portent notamment sur :

- La date d'achat.
- La date de livraison réelle.
- La date de livraison estimée.
- La durée de livraison.
- Le retard de livraison.

Les anomalies temporelles sont identifiées à l'aide de l'indicateur `date_anomaly`.

### 4.7. Cohérence financière

Les montants des articles sont calculés selon la règle suivante :

    montant_total = prix + frais_transport

Les anomalies financières sont identifiées à l'aide de l'indicateur `amount_anomaly`.

Les écarts entre les montants des articles et les paiements sont contrôlés sans modifier arbitrairement les données sources.

### 4.8. Satisfaction client

Le score des avis clients permet de définir la variable cible du projet Machine Learning :

- Score inférieur ou égal à 2 : client mécontent.
- Score supérieur à 2 : client non mécontent.
- Score indisponible : satisfaction inconnue.

## 5. Résultats après transformation

| Table staging | Nombre de lignes |
|---|---:|
| customers | 99 441 |
| orders | 99 441 |
| order_items | 112 650 |
| products | 32 951 |
| sellers | 3 095 |
| payments | 99 440 |
| reviews | 98 673 |
| geolocation | 19 015 |

Les transformations réduisent la redondance des paiements, des avis et des données géographiques tout en conservant les volumes des commandes et des articles.

## 6. Validation des montants financiers

Les montants sont exprimés en réaux brésiliens (BRL).

| Indicateur | Montant |
|---|---:|
| Total des prix des articles | 13 591 643,70 R$ |
| Total des frais de transport | 2 251 909,54 R$ |
| Total articles et transport | 15 843 553,24 R$ |
| Total des paiements | 16 008 872,12 R$ |

Le montant des paiements et le montant des articles avec transport représentent deux mesures distinctes.

Les écarts observés ne sont pas automatiquement corrigés sans justification métier.

## 7. Validation du Data Warehouse

| Contrôle | Résultat |
|---|---|
| Conservation du nombre de commandes | 99 441 |
| Conservation du nombre d'articles | 112 650 |
| Conservation du montant des ventes | Validé |
| Conservation des frais de transport | Validé |
| Conservation du montant des paiements | Validé |
| Respect du grain des faits | Validé |
| Tests automatiques | Validés |

Les contrôles sont intégrés dans les fichiers `sql/qualite.sql`, `sql/etl.sql` et `tests/validation.sql`.

## 8. Traçabilité des données

Les données brutes sont conservées dans le schéma `src`.

Les transformations sont réalisées dans le schéma `staging`.

Les données décisionnelles sont chargées dans le schéma `dw`.

Cette séparation facilite la traçabilité des transformations et la reproduction des traitements.

## 9. Limites

La validation technique ne signifie pas que toutes les anomalies présentes dans le dataset original ont disparu.

Certaines valeurs manquantes et différences financières sont conservées afin de respecter les données sources.

Leur interprétation doit être prise en compte dans les analyses BI et dans la préparation du modèle Machine Learning.

## 10. Conclusion

Les contrôles de qualité et les transformations réalisés permettent d'obtenir un Data Warehouse cohérent et exploitable.

La dernière exécution complète du pipeline, réalisée le 20 décembre 2026, s'est terminée avec succès et tous les tests automatiques bloquants ont été validés.
## 11. Validation de la sauvegarde et de la restauration

### 11.1. Sauvegarde du Data Warehouse

Le 23 décembre 2026, une sauvegarde de la base de données `olist_bi` a été réalisée afin de garantir la disponibilité et la possibilité de récupération des données du projet.

| Paramètre | Valeur |
|---|---|
| SGBD | PostgreSQL 18.6 |
| Base de données | `olist_bi` |
| Date de sauvegarde | 23/12/2026 |
| Fichier | `olist_bi_backup_20261223.backup` |
| Format | Custom |
| Compression | gzip |
| Taille | 86 783 785 octets |
| Nombre d'entrées dans l'archive | 120 |
| Schémas métier sauvegardés | `src`, `staging`, `dw` |
| Statut | Succès |

Le contenu de l'archive a été vérifié à l'aide de l'utilitaire `pg_restore --list`.

### 11.2. Test de restauration

La sauvegarde a été restaurée dans une base de données indépendante nommée `olist_bi_restore_test`, sans modifier la base principale.

Cette opération permet de vérifier que la sauvegarde est exploitable en cas de perte ou de corruption des données.

### 11.3. Comparaison des volumes

| Table | Base originale | Base restaurée | Écart |
|---|---:|---:|---:|
| `dw.fact_commandes` | 99 441 | 99 441 | 0 |
| `dw.fact_ventes` | 112 650 | 112 650 | 0 |

Les volumes des deux tables de faits sont identiques après restauration.

### 11.4. Validation automatique après restauration

Le script `tests/validation.sql` a été exécuté sur la base restaurée.

| Contrôle automatique bloquant | Résultat |
|---|---|
| Conservation du volume des commandes | Validé |
| Conservation du volume des ventes | Validé |
| Validation de la dimension client | Validé |
| Validation de la dimension produit | Validé |
| Validation de la dimension vendeur | Validé |
| Conservation du montant des ventes | Validé |
| Conservation des frais de transport | Validé |
| Conservation du montant des paiements | Validé |
| Absence de délais négatifs | Validé |
| Cohérence de la variable cible ML | Validé |

Le message retourné par PostgreSQL est :

    NOTICE: SUCCES : Tous les tests automatiques ont ete valides.

Le temps d'exécution observé est de 2,429 secondes.

### 11.5. Conservation de la sauvegarde

Le fichier de sauvegarde est conservé en dehors du dépôt Git afin de ne pas alourdir le projet et de limiter la diffusion des données.

### 11.6. Conclusion du test de restauration

Le test de restauration réalisé le 23 décembre 2026 confirme que la sauvegarde PostgreSQL est exploitable.

Les volumes des deux tables de faits sont conservés et l'ensemble des tests automatiques bloquants est validé sur la base restaurée.

Cette validation renforce la fiabilité et la capacité de récupération du Data Warehouse utilisé pour les analyses BI et les traitements Machine Learning.