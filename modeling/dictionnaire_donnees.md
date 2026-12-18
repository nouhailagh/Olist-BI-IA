# Dictionnaire de données — Entrepôt Olist

Projet Olist BI & IA — ENSA Tétouan, BDIA — 2026-2027

## 1. Conventions

Ce modèle logique PostgreSQL complète kpi.md et processus_grain.md. Tous les objets décrits sont dans dw sauf mention contraire. PK = clé primaire, FK = clé étrangère, UQ = unicité, NN = NOT NULL. Les clés techniques sont générées lors de l’ETL ; la clé 0 est réservée au membre inconnu de chaque dimension. Les identifiants sources des membres inconnus utilisent une valeur technique réservée (`__UNKNOWN__`), jamais confondue avec une valeur réelle. Pour la géographie inconnue, utiliser spécifiquement code_postal_prefixe = 00000, ville = Unknown, etat = ZZ, pays = Brésil ; vérifier l’absence de collision avec une valeur source.

Les montants sont exprimés en BRL et stockés en NUMERIC, non en flottants. Les NULL inconnus ne sont pas remplacés par zéro, sauf agrégats de comptage et sommes sans ligne article explicitement définis.

## 2. dw.dim_date

**Grain :** Une ligne par date calendrier ; une ligne inconnue.
| Colonne | Type PostgreSQL | Contraintes | Source / signification |
|---|---|---|---|
| date_key | integer | PK | Clé de substitution (date inconnue = 0) |
| date_complete | date | UQ, NULL pour inconnue | Date calendrier |
| jour | smallint | NULL pour inconnue | Jour du mois |
| mois | smallint | NULL pour inconnue | Mois 1–12 |
| trimestre | smallint | NULL pour inconnue | Trimestre 1–4 |
| annee | smallint | NULL pour inconnue | Année |
| jour_semaine | smallint | NULL pour inconnue | Jour ISO 1–7 |
| annee_mois | varchar(7) | NULL pour inconnue | YYYY-MM, tri chronologique |

## 3. dw.dim_client

**Grain :** Une ligne par customer_id ; customer_unique_id sert au comptage des clients réels.
| Colonne | Type PostgreSQL | Contraintes | Source / signification |
|---|---|---|---|
| client_key | bigint | PK | Clé de substitution |
| customer_id | text | UQ, NN | customers.customer_id, identifiant d’achat |
| customer_unique_id | text | NULL autorisé | Identifiant client réel ; non unique dans la dimension |

## 4. dw.dim_produit

**Grain :** Une ligne par product_id.
| Colonne | Type PostgreSQL | Contraintes | Source / signification |
|---|---|---|---|
| produit_key | bigint | PK | Clé de substitution |
| product_id | text | UQ, NN | products.product_id |
| categorie_portugais | text | NULL autorisé | products.product_category_name |
| categorie_anglais | text | NN | Traduction ; Unknown si absente |
| poids_g | integer | NULL autorisé | products.product_weight_g |
| longueur_cm | integer | NULL autorisé | products.product_length_cm |
| largeur_cm | integer | NULL autorisé | products.product_width_cm |
| hauteur_cm | integer | NULL autorisé | products.product_height_cm |

## 5. dw.dim_vendeur

**Grain :** Une ligne par seller_id.
| Colonne | Type PostgreSQL | Contraintes | Source / signification |
|---|---|---|---|
| vendeur_key | bigint | PK | Clé de substitution |
| seller_id | text | UQ, NN | sellers.seller_id |

## 6. dw.dim_geographie

**Grain :** Une ligne par combinaison normalisée (code postal, ville, État) ; jamais par code postal seul.
| Colonne | Type PostgreSQL | Contraintes | Source / signification |
|---|---|---|---|
| geographie_key | bigint | PK | Clé de substitution |
| code_postal_prefixe | varchar(5) | NN, UQ composite | Préfixe postal source, préservé avec zéros initiaux |
| ville | text | NN, UQ composite | Ville normalisée |
| etat | varchar(2) | NN, UQ composite | État brésilien (UF) |
| pays | text | NN | Brésil |

## 7. dw.dim_statut

**Grain :** Une ligne par statut de commande.
| Colonne | Type PostgreSQL | Contraintes | Source / signification |
|---|---|---|---|
| statut_key | bigint | PK | Clé de substitution |
| order_status | text | UQ, NN | orders.order_status |
| libelle_statut | text | NN | Libellé lisible |

## 8. dw.fact_ventes

**Grain :** Une ligne par couple (order_id, order_item_id).
| Colonne | Type PostgreSQL | Contraintes | Source / signification |
|---|---|---|---|
| vente_key | bigint | PK | Clé de substitution |
| order_id | text | NN, UQ composite | orders.order_id ; identifiant dégénéré |
| order_item_id | integer | NN, UQ composite | order_items.order_item_id |
| client_key | bigint | FK → dim_client, NN | Client de la commande |
| geographie_client_key | bigint | FK → dim_geographie, NN | Adresse de livraison du client |
| statut_key | bigint | FK → dim_statut, NN | Statut de la commande |
| date_achat_key | integer | FK → dim_date, NN | Date d’achat |
| date_livraison_key | integer | FK → dim_date, NN | Date de livraison réelle ; 0 si absente |
| date_estimee_key | integer | FK → dim_date, NN | Date de livraison estimée ; 0 si absente |
| produit_key | bigint | FK → dim_produit, NN | Produit de la ligne |
| vendeur_key | bigint | FK → dim_vendeur, NN | Vendeur de la ligne |
| geographie_vendeur_key | bigint | FK → dim_geographie, NN | Localisation du vendeur |
| prix | numeric(14,2) | NN, ≥ 0 | order_items.price ; BRL hors port |
| frais_port | numeric(14,2) | NN, ≥ 0 | order_items.freight_value ; BRL |
| delai_livraison | integer | NULL autorisé | Jours calendaires depuis achat ; livré et dates valides |
| retard_livraison | integer | NULL autorisé | Jours signés par rapport à date estimée ; livré et dates valides |
| note_client | smallint | NULL ou 1–5 | Dernier avis valide ; NULL si absent |

## 9. dw.fact_commandes

**Grain :** Une ligne par order_id, y compris les commandes sans article.
| Colonne | Type PostgreSQL | Contraintes | Source / signification |
|---|---|---|---|
| order_id | text | PK | Identifiant naturel ; une ligne par commande valide de Orders |
| client_key | bigint | FK → dim_client, NN | Client de la commande |
| geographie_client_key | bigint | FK → dim_geographie, NN | Adresse de livraison du client |
| statut_key | bigint | FK → dim_statut, NN | Statut de la commande |
| date_achat_key | integer | FK → dim_date, NN | Date d’achat |
| date_livraison_key | integer | FK → dim_date, NN | Date de livraison réelle ; 0 si absente |
| date_estimee_key | integer | FK → dim_date, NN | Date de livraison estimée ; 0 si absente |
| achat_ts | timestamp | NULL autorisé | order_purchase_timestamp |
| livraison_ts | timestamp | NULL autorisé | order_delivered_customer_date |
| estimee_ts | timestamp | NULL autorisé | order_estimated_delivery_date |
| delai_livraison | integer | NULL autorisé | Jours calendaires depuis achat ; livré et dates valides |
| retard_livraison | integer | NULL autorisé | Jours signés par rapport à date estimée ; livré et dates valides |
| note_client | smallint | NULL ou 1–5 | Dernier avis valide ; NULL si absent |
| avis_retenu_ts | timestamp | NULL autorisé | Date de réponse du dernier avis valide retenu |
| premier_avis_ts | timestamp | NULL autorisé | Min des dates de création/réponse disponibles des avis de la commande |
| avis_date_inconnue | boolean | NN | Au moins un avis a une date de création/réponse nécessaire inconnue |
| prix_total | numeric(16,2) | NN, ≥ 0 | Somme des prix des articles chargés ; 0 sans article |
| frais_port_total | numeric(16,2) | NN, ≥ 0 | Somme du port des articles chargés ; 0 sans article |
| nb_articles | integer | NN, ≥ 0 | Nombre de lignes article chargées |
| nb_vendeurs | integer | NN, ≥ 0 | Nombre distinct de vendeurs connus |
| montant_paye | numeric(16,2) | NULL autorisé | Somme des montants de paiement ; NULL si absent |
| nb_paiements | integer | NN, ≥ 0 | Nombre de transactions de paiement |
| mode_paiement_principal | text | NULL autorisé | Type du paiement de montant maximal, égalité : payment_sequential minimal |
| nb_echeances | integer | NULL autorisé | payment_installments du paiement principal |
| categorie_principale | text | NULL autorisé | Catégorie du plus grand CA article dans la commande ; égalité alphabétique |
| meme_etat_vendeurs | boolean | NULL autorisé | Vrai si tous vendeurs connus sont dans État du client, faux si au moins un différent, NULL si indéterminé |

## 10. dw.score_mecontentement

**Grain :** Une ligne par commande scorée (dernier score retenu).
| Colonne | Type PostgreSQL | Contraintes | Source / signification |
|---|---|---|---|
| order_id | text | PK, FK → fact_commandes | Commande scorée |
| probabilite | numeric(8,7) | NN, 0–1 | Score du modèle pour classe 1 |
| classe_predite | smallint | NN, 0 ou 1 | Classification selon seuil validé |
| date_calcul | timestamp | NN | Date du scoring |

## 11. Relations et cardinalités

Chaque FK de fact_ventes et fact_commandes pointe vers une seule ligne de dimension (1 → N depuis la dimension). Les clés date sont trois rôles vers dim_date ; les deux clés géographiques de fact_ventes pointent vers dim_geographie. fact_commandes n’a pas de produit ou vendeur unique. La paire order_id/order_item_id est unique dans fact_ventes. Une commande peut avoir zéro à plusieurs articles. Dans PostgreSQL, fact_ventes.order_id peut référencer fact_commandes.order_id (charger fact_commandes d’abord ou utiliser une table intermédiaire d’agrégats articles). En BI, éviter les chemins de filtrage ambigus et ne pas activer une relation bidirectionnelle générale entre les faits.

## 12. Vues et structures techniques

- dw.vue_commandes : vue explicite sur fact_commandes, une ligne par commande, destinée aux analyses globales, sans joindre les articles.

- dw.vue_apprentissage : sélection des commandes livrées, dates valides, note non NULL ; target = CASE WHEN note_client <= 2 THEN 1 ELSE 0 END. Exclure les avis dont la chronologie n’est pas compatible avec un scoring avant avis. Les dates d’avis et la note ne sont jamais utilisées comme features. Les variables de paiement sont facultatives (pas de date de paiement dans cette source : exclure du modèle si leur disponibilité avant livraison ne peut pas être défendue). Le split temporel devra contrôler la disponibilité des labels à la coupure.

- staging.rejets : rejet_key bigint PK, source_table text NN, source_identifiant text, motif text NN, donnees_source jsonb NN, date_rejet timestamp NN, execution_id text NN. Une ligne par ligne rejetée et exécution ; motifs multiples regroupés.

- src : huit tables brutes correspondant aux huit CSV exigés. Le CSV de géolocalisation optionnel n’est pas nécessaire pour la carte par État.

- staging : typage, contrôles, catégories, avis sélectionnés, agrégats de paiement et d’articles. Pas de jointure directe entre tables 1-N brutes.

## 13. Classification des mesures (alignée sur kpi.md)
| Mesure | Classification | Agrégation correcte |
|---|---|---|
| prix, frais_port | Additive au grain article | SUM |
| prix_total, frais_port_total, montant_paye | Additive au grain commande | SUM sur commandes distinctes, pas par catégorie sans allocation |
| nb_articles, nb_paiements | Additive au grain commande | SUM une fois par commande |
| nb_vendeurs, nombre de commandes, clients uniques | Non additive en comptage distinct | Recalculer DISTINCT au contexte ; nb_vendeurs par commande peut être sommé seulement comme occurrences, pas vendeurs uniques |
| delai_livraison, retard_livraison, note_client | Non additive pour les KPI | Moyenne par commande valide ; pas de SUM sur les articles |
| panier moyen, taux de retard, part CA, croissance, taux de mécontentement | Non additive | Rapport recalculé sur les totaux ; NULL si dénominateur nul |
| probabilite, précision, rappel, F1 | Non additive | Évaluation par commande ; métriques recalculées sur la matrice de confusion |

Aucune mesure semi-additive de type stock instantané n’est nécessaire ici. Des sommes de délais/notes au grain commande peuvent être utilisées comme numérateurs de moyennes, mais pas comme indicateurs de performance autonomes.

## 14. Axes et KPI : couverture
| KPI | Base de calcul | Dimensions ou filtres |
|---|---|---|
| CA brut/livré, panier, croissance mensuelle, top catégories, part du CA, ROLLUP | fact_ventes : SUM(prix), COUNT(DISTINCT order_id), LAG sur mois d’achat | Date achat, produit, géographie client, statut |
| Délai moyen, taux de retard, 5 États mal servis | fact_commandes ; statut livré et dates pertinentes non NULL | Date achat, géographie client ; par produit/vendeur via order_id distincts |
| Note moyenne, tranches retard (0, 1–3, 4–7, >7) | fact_commandes ; note non NULL et retard calculable pour comparaison | Tranche calculée, date, géographie client ; produit/vendeur via order_id distincts |
| RANK vendeurs par CA dans chaque État | fact_ventes, SUM(prix) | Vendeur, géographie vendeur |
| Vendeurs à surveiller (≥20 commandes, note moyenne <3) | Couples vendeur/order_id distincts, puis notes de fact_commandes | Vendeur, État vendeur et filtres |
| Clients à risque | score_mecontentement + fact_commandes ; filtre catégorie par fact_ventes distinct order_id | Date, géographie client, catégorie |

## 15. Contrôles attendus avant validation

- Unicité des clés, absence de FK orphelines, dates cohérentes et note valide.

- Lignes articles lues = lignes articles chargées + lignes articles rejetées ; idem pour Orders.

- SUM(src.order_items.price) = SUM(dw.fact_ventes.prix) si aucun prix valide n’est rejeté ; sinon documenter le montant rejeté et corriger/rejouer pour satisfaire le contrôle d’égalité du sujet.

- Vérifier le CA de référence du notebook (13 591 643,70 BRL), la présence des commandes sans article et la concordance des mesures répétées avec fact_commandes.

- Le modèle n’a pas encore été créé ni testé sur PostgreSQL ; seuils dashboard, périmètre CA et politique d’avis restent à confirmer avec l’équipe.