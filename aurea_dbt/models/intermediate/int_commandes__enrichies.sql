-- models/intermediate/int_commandes__enrichies.sql
select
    o.order_id,
    c.customer_unique_id                         as client_id,
    o.order_status,
    o.purchased_at                         as order_purchase_timestamp,
    o.delivered_at                         as order_delivered_customer_date,
    o.estimated_delivery_at                as order_estimated_delivery_date,
    l.nb_articles,
    l.montant_articles,
    l.montant_frais_port,
    p.montant_paye,
    p.nb_paiements,
    a.note_moyenne
from {{ ref('stg_orders') }} o
join      {{ ref('stg_customers') }}                  c using (customer_id)
left join {{ ref('int_lignes__agregees_commande') }}   l using (order_id)
left join {{ ref('int_paiements__agreges_commande') }} p using (order_id)
left join {{ ref('int_avis__agreges_commande') }}      a using (order_id)