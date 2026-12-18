# Choix du processus métier et du grain
Projet Olist BI & IA — ENSA Tétouan, BDIA — 2026-2027

## 1. Références et périmètre
Ce document complète `kpi.md` (définition des indicateurs, axes et règles de calcul), le cahier des charges du professeur N. EL AYAT (étape 1, p. 2) et le notebook d'exploration. Il décrit la conception proposée ; aucun ETL ni chargement n'est exécuté ici.

## 2. Processus métier
Le processus retenu est la vente sur la marketplace Olist, de la commande jusqu'à la livraison et à l'évaluation du client. Le paiement est une information complémentaire. Le modèle doit permettre de suivre les ventes, la livraison, la satisfaction et les vendeurs, puis de prédire le mécontentement à la livraison.

| Domaine | Événement ou information | Source |
|---|---|---|
| Ventes | Achat d'un article auprès d'un vendeur | Orders, Order items, Products, Sellers |
| Logistique | Livraison réelle comparée à la date estimée | Orders |
| Satisfaction | Avis enregistré pour une commande | Reviews |
| Paiement | Transactions associées à une commande | Payments |
| Géographie | Localisation du client et du vendeur | Customers, Sellers |

## 3. Comparaison des grains

| Critère | Une ligne par commande | Une ligne par article commandé |
|---|---|---|
| Identifiant source | order_id | (order_id, order_item_id) |
| Lignes sources observées | 99 441 | 112 650 |
| CA et panier moyen | Simple pour la commande | Prix additif ; panier = CA / commandes distinctes |
| CA par produit/catégorie | Détail perdu sans structure supplémentaire | Direct |
| CA par vendeur | Ambigu si plusieurs vendeurs | Direct |
| Retards et notes | Une seule occurrence par commande | Valeurs répétées à dédupliquer |
| Commandes sans article | Conservées | Absentes par définition |
| Défi IA | Adapté à la cible par commande | Agrégation nécessaire |

**Phrase de grain retenue :** chaque ligne de dw.fact_ventes représente un article commandé sur Olist, identifié de façon unique par le couple (order_id, order_item_id).

Ce choix permet les analyses fines exigées (catégories, vendeurs, États) sans inventer de répartition du prix. Le grain n'est pas le produit : un même produit peut apparaître dans plusieurs lignes.

## 4. Exemple fictif et double comptage

| Commande | Article | Vendeur | Prix (BRL) | Note | Retard (j) |
|---|---|---|---:|---:|---:|
| C001 | 1 | A | 200 | 4 | 2 |
| C001 | 2 | B | 100 | 4 | 2 |
| C001 | 3 | A | 50 | 4 | 2 |
| C002 | 1 | B | 150 | 2 | 8 |

- CA brut = 500 BRL ; nombre de commandes avec article = 2 ; panier moyen = 250 BRL.
- La moyenne directe des notes des quatre lignes donne 3,5/5, ce qui est faux pour une moyenne par commande.
- La vraie moyenne par commande est (4 + 2)/2 = 3/5. Le délai/retard est également calculé une seule fois par commande.
- Par vendeur, la commande C001 apparaît une fois pour A et une fois pour B ; on ne peut pas additionner les nombres de commandes des vendeurs pour obtenir le total global.

## 5. Solution de modélisation
- `dw.fact_ventes` : étoile principale au grain article, avec les cinq mesures demandées (prix, frais de port, délai, retard, note). Les trois dernières sont répétées pour respecter le cahier des charges mais ne sont pas sommables au grain article.
- `dw.fact_commandes` : table complémentaire au grain commande, chargée à partir d'Orders même si aucun article n'existe. Elle contient les mesures logistiques, la note sélectionnée et les agrégats des articles/paiements.
- `dw.vue_commandes` : vue de lecture de fact_commandes pour SQL, Power BI et la préparation IA. Elle n'est pas une simple agrégation de fact_ventes, qui ferait perdre les commandes sans article.
- Pour une analyse au niveau commande filtrée par catégorie ou vendeur, sélectionner d'abord les order_id distincts de fact_ventes dans le contexte de filtre, puis utiliser fact_commandes. Ne jamais joindre à des avis/paiements bruts pour calculer les KPI.
- Les six dimensions sont partagées selon leur pertinence. Les dates et géographies ont plusieurs rôles (une seule table physique chacune).

## 6. Règles métier compatibles avec kpi.md
1. CA brut de référence = somme des prix des articles, hors port, tous statuts. Le notebook donne 13 591 643,70 BRL ; ce total doit être retrouvé après l'ETL ou tout écart expliqué par les rejets. CA livré = même somme limitée au statut delivered. Proposer CA livré comme KPI commercial principal et CA brut pour la réconciliation ; le périmètre dashboard doit être validé en équipe. Les comptes de commandes et le panier moyen doivent employer le même périmètre ; le panier commercial compte les commandes avec articles dans le filtre. Le nombre global de commandes (tous statuts, y compris sans article) est un KPI distinct.
2. Conserver une seule note valide (1 à 5) par commande : dernier avis selon review_answer_timestamp DESC NULLS LAST, puis review_creation_date DESC NULLS LAST, review_id et note en dernier départage déterministe. Si aucun avis valide : NULL. Les avis bruts sont conservés. Une note de commande multi-vendeur n'attribue pas la responsabilité d'un retard à un vendeur.
3. Vendeurs à surveiller : au moins 20 commandes distinctes et moyenne des notes strictement inférieure à 3, comme imposé par le sujet. Exclure les notes NULL de la moyenne et afficher le nombre de commandes notées.
4. Délai en jours calendaires = date réelle - date d'achat, uniquement pour les commandes livrées où les dates sont cohérentes. Retard signé = date réelle - date estimée ; retard positif = livraison tardive. Les livraisons à temps ou anticipées forment la classe « 0 jour » pour les tranches.
5. Taux de retard = commandes livrées tardives / commandes livrées dont le retard est calculable × 100. Signaler séparément les livraisons non évaluables ; ne pas les assimiler à des livraisons à temps.
6. Catégories manquantes ou sans traduction : conserver l'article et la catégorie source si disponible, afficher Unknown comme catégorie anglaise lorsque la traduction manque.
7. Les ratios sont recalculés sur les numérateurs/dénominateurs du contexte ; division par zéro → NULL. Les totaux par groupe de commandes ne sont pas additifs.
8. Écarts de paiement : calculer somme des paiements moins (prix + port) après agrégation séparée par commande, signaler les écarts absolus > 0,01 BRL ; ne pas modifier artificiellement le prix source.
9. Défi IA : une ligne par commande livrée et notée, cible note ≤ 2 ; exclure avis et données postérieures à la livraison des variables d'entrée. Exclure des exemples de prédiction pré-avis les commandes dont le premier avis est déjà enregistré avant ou à la livraison ; signaler les dates d'avis inconnues. Séparation temporelle à la livraison, labels d'entraînement disponibles à la date de coupure.

## 7. Résultat attendu de cette étape
Le grain, les dimensions, le dictionnaire et le schéma en étoile définissent la structure à implémenter ensuite dans PostgreSQL. Les contrôles qualité du notebook seront reproduits dans SQL ; aucune donnée brute n'est modifiée.
