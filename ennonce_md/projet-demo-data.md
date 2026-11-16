# Projet de démonstration — « Aurea »

**Format** : mission client fictive, 8 à 10 jours de travail, un seul bloc.
**Objectif** : produire un livrable montrable en rendez-vous, pas un exercice technique.

---

## 1. Le cas

> **Aurea** est une marketplace B2C de 90 personnes. Elle vend via un site propre et
> plusieurs vendeurs partenaires. Les chiffres de vente circulent dans trois fichiers
> Excel différents qui ne tombent jamais d'accord. La direction veut savoir combien de
> commandes elle recevra le mois prochain pour dimensionner son service client et ses
> stocks. Personne en interne ne sait dire si les données actuelles permettent de
> répondre à cette question.

Ce cadrage n'est pas décoratif. C'est lui qui transforme un projet GitHub en support
commercial, et c'est exactement le brief que tu recevras d'une PME réelle.

## 2. Les données

**Source principale** : jeu de données e-commerce Olist (Kaggle, licence ouverte).
~100 000 commandes, 2016-2018, 9 tables relationnelles.

Pourquoi celui-là : c'est une vraie base transactionnelle relationnelle avec de vrais
défauts. C'est le seul jeu public qui reproduit fidèlement ce que tu trouveras chez un
client — des jointures qui dupliquent, des dates incohérentes, des référentiels
incomplets.

**Sources externes à ajouter** (l'enrichissement fait partie de la démonstration) :
- jours fériés du pays concerné (bibliothèque `holidays` en Python)
- météo quotidienne via l'API open-meteo (gratuite, sans clé) sur la zone principale

**Alternatives françaises** si tu préfères des données locales : les comptages vélo
horaires de la Ville de Paris (excellente série temporelle, forte sensibilité météo),
ou les données de fréquentation de transport en open data. Elles sont plus propres, donc
moins démonstratives sur la partie qualité.

## 3. Architecture cible

```
Sources brutes ──▶ BigQuery (palier gratuit)
                        │
                   dbt Core
                        ├── staging      (1 modèle par table source, typage, renommage)
                        ├── intermediate (déduplication, résolution des fan-outs)
                        └── marts        (schéma en étoile + table de série quotidienne)
                        │
                        ├──▶ Python : prévision (artefacts réécrits dans BigQuery)
                        └──▶ Metabase : restitution
                        
GitHub Actions : exécution quotidienne + tests + alerte
```

Coût réel : 0 €. BigQuery reste dans le palier gratuit à ce volume, dbt Core et Metabase
sont open source, GitHub Actions est gratuit sur dépôt privé jusqu'à 2 000 min/mois.

---

## 4. Les lots

Un lot à la fois, terminé avant de passer au suivant. Ne travaille jamais deux lots en
parallèle.

### Lot 1 — Socle et staging (2 jours)

- Dépôt GitHub, projet dbt initialisé, connexion BigQuery
- Chargement des tables brutes (script Python simple, pas d'outil d'ingestion)
- Un modèle staging par table : typage explicite, renommage en convention unique,
  aucune logique métier à ce stade
- Tests dbt sur chaque clé primaire : `unique`, `not_null`
- Tests `relationships` sur chaque clé étrangère

**Fin de lot** : `dbt build` passe au vert, et tu sais lister les tests qui ont échoué
avant que tu ne corriges quoi que ce soit. Note-les — c'est la matière du lot 2.

### Lot 2 — Modélisation (2 jours)

- Couche intermediate : résolution des duplications de jointure, déduplication,
  reconstruction des montants au bon grain
- Marts en étoile : une table de faits `commandes`, une table de faits `lignes de
  commande`, les dimensions client / produit / vendeur / date
- Une table `serie_commandes_jour` : une ligne par jour, volume, chiffre d'affaires,
  panier moyen — c'est l'entrée du modèle de prévision
- Tests métier, pas seulement techniques : cohérence des totaux entre grains, absence de
  dates futures, montants positifs, pas de trou dans le calendrier
- `dbt docs generate` : le lineage doit être lisible de bout en bout

**Fin de lot** : tu peux expliquer en une phrase, à un non-technicien, pourquoi le
chiffre d'affaires calculé naïvement était faux.

### Lot 3 — Prévision (2 à 3 jours)

Cible : volume de commandes quotidien, horizon 28 jours.

L'ordre compte, ne le change pas :

1. **Baseline saisonnier naïf** (valeur à J-7). C'est ta référence permanente. Tout
   modèle qui ne bat pas ce baseline est un modèle inutile — et ça arrive souvent.
2. **Modèle additif** (Prophet ou `statsmodels`) : tendance + saisonnalité hebdomadaire
   et annuelle + jours fériés.
3. **Gradient boosting** (LightGBM) sur features calendaires, décalages, moyennes
   glissantes, météo.

Exigences non négociables :
- **Validation croisée temporelle glissante**, jamais de découpage aléatoire
- MAE **et** MAPE, avec une phrase expliquant pourquoi le MAPE devient trompeur sur les
  jours à faible volume
- Comparaison systématique au baseline, affichée
- **Intervalles de prédiction**, pas seulement un chiffre central
- Une section explicite : *ce que ce modèle ne peut pas prévoir*

**Fin de lot** : tu sais dire lequel des trois tu recommanderais à un client et pourquoi
— la réponse n'est pas forcément le plus sophistiqué.

### Lot 4 — Orchestration (1 jour)

- Workflow GitHub Actions : cron quotidien, `dbt build` puis réentraînement, alerte en
  cas d'échec
- Secrets gérés proprement (jamais de clé dans le dépôt)
- Un contrôle de dérive : si l'erreur des 14 derniers jours dépasse un seuil, le
  workflow échoue et alerte

Ce dernier point est ce qui justifie ton abonnement de suivi mensuel. Il vaut plus, en
argument commercial, que le modèle lui-même.

### Lot 5 — Restitution et note client (2 jours)

- Metabase branché sur les marts : un tableau de bord de pilotage (volumes, tendance,
  saisonnalité) et un tableau de suivi de la prévision (réalisé vs prévu, erreur
  glissante)
- **Une note de 2 pages maximum**, écrite pour le dirigeant d'Aurea :
  - ce qui était faux dans les données, et ce que ça coûtait
  - ce qu'on peut prévoir, avec quelle précision, à quel horizon
  - ce qu'on ne peut pas prévoir et pourquoi
  - les trois chantiers suivants, chiffrés

Cette note est le vrai livrable. C'est aussi le prototype de ton rapport de diagnostic à
4 500 € — tu la réutiliseras telle quelle, en changeant les chiffres.

### Lot 6 — Publication (0,5 jour)

README avec le cadrage client en ouverture, une capture du lineage dbt, une capture du
tableau de bord, la note en PDF. Le code vient après, pas avant.

---

## 5. Les pièges à trouver

Ils sont réellement dans les données. Ne les cherche pas dans cette liste avant d'avoir
lancé tes tests — l'exercice, c'est de les découvrir.

- Une commande peut avoir plusieurs lignes d'articles. La jointure naïve gonfle le
  chiffre d'affaires. C'est **le** piège classique, et c'est celui que tu raconteras en
  rendez-vous.
- Les paiements peuvent être fractionnés en plusieurs échéances : même effet de double
  comptage, sur une autre table.
- Certaines dates de livraison sont antérieures à l'expédition. Incohérence logique
  invisible sans test.
- Le début et la fin de la série sont tronqués : quelques commandes isolées au tout
  début, un dernier mois incomplet. Entraîner un modèle dessus produit une tendance
  fausse. **C'est le piège le plus important du projet** — il est invisible à l'œil et il
  fausse tout.
- Un pic isolé de très forte activité (opération commerciale) : à traiter comme
  événement, pas comme saisonnalité.
- Référentiel produit incomplet : des catégories manquantes ou non traduites.

Chacun de ces points devient une anecdote de vente. « Chez un client, les trois quarts
de l'écart entre deux reportings venaient d'une seule jointure » vaut mieux que
n'importe quelle liste de compétences.

---

## 6. Ce que le projet prouve

| Compétence | Où elle apparaît |
|---|---|
| Data modeling | Lot 2, schéma en étoile, lineage documenté |
| Data quality | Lots 1-2, tests déclaratifs, pièges identifiés |
| Prévision | Lot 3, méthode de validation, honnêteté sur les limites |
| Industrialisation | Lot 4, orchestration, contrôle de dérive |
| Dashboard | Lot 5 |
| Traduction métier | La note client, lot 5 |
| dbt / BigQuery / GitHub Actions | Transverse — les trois manques de ton profil |

---

## 7. Garde-fous

**Une seule chose interdite : élargir le périmètre.** Pas de second jeu de données, pas
d'API à construire, pas d'interface web, pas de deep learning. La tentation viendra au
lot 3, quand le modèle sera décevant — c'est le moment de passer au lot 4, pas
d'ajouter un modèle.

**Si un lot dépasse son budget de temps de plus de 50 %, livre en l'état et avance.**
Un projet fini et imparfait vaut infiniment plus qu'un projet parfait abandonné au lot 3.

**La note client se rédige même si tout n'est pas terminé.** C'est la pièce la plus
réutilisable commercialement, et c'est celle qu'on sacrifie toujours en dernier recours.
Ne la sacrifie pas.
