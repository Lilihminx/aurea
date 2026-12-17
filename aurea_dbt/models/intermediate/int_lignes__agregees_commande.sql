select
    order_id,
    count(*)                   as nb_articles,
    count(distinct product_id) as nb_produits_distincts,
    count(distinct seller_id)  as nb_vendeurs,
    sum(price)                 as montant_articles,
    sum(freight_value)         as montant_frais_port
from {{ ref('stg_order_items') }}
group by order_id
