-- models/marts/fct_commandes.sql
select
    order_id,
    client_id,
    order_status                                     as statut,
    date(order_purchase_timestamp)                   as date_commande,
    order_purchase_timestamp,
    coalesce(nb_articles, 0)                         as nb_articles,
    coalesce(montant_articles, 0)
      + coalesce(montant_frais_port, 0)              as chiffre_affaires,
    montant_paye,
    nb_paiements,
    note_moyenne,
    -- délai réel : achat → livraison
    date_diff(date(order_delivered_customer_date),
              date(order_purchase_timestamp), day)   as delai_livraison_j,
    -- écart avec la promesse : positif = en retard, négatif = en avance
    date_diff(date(order_delivered_customer_date),
              date(order_estimated_delivery_date), day) as ecart_vs_prevu_j,
    order_status not in ('canceled', 'unavailable')  as est_valide,
    order_status = 'delivered'                       as est_livree
from {{ ref('int_commandes__enrichies') }}