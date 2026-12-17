-- models/marts/fct_lignes_commande.sql
select
    i.order_id,
    i.order_item_id,
    i.product_id,
    i.seller_id,
    c.customer_unique_id                 as client_id,
    date(o.purchased_at)                 as date_commande,
    i.price                              as prix,
    i.freight_value                      as frais_port,
    i.price + i.freight_value            as montant_ligne
from {{ ref('stg_order_items') }} i
join {{ ref('stg_orders') }}    o using (order_id)
join {{ ref('stg_customers') }} c using (customer_id)