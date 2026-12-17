-- gestion des doublons 
-- CA réel : quel type de commandes génèrent réellement du chiffre d'affaires ?
-- créer une table de commandes consolidée (1e ligne avec clé unique order id)
-- CA "naïf" : jointure directe orders × items × payments
-- stg_order_reviews note de satisfaction allant de 1 à 5 pour le scoring ou l'analyse nlp 

-- CA correct : payments seuls
select sum(payment_value) as payment_total from {{ ref('stg_order_payments') }}

union all

-- CA "naïf" : jointure directe orders × items × payments
select sum(p.payment_value) as payment_total
from {{ ref('stg_orders') }} o
join {{ ref('stg_order_items') }} i using (order_id)
join {{ ref('stg_order_payments') }} p using (order_id)
;
-- 16008872,12 20308134,71

-- CA détaillé par statut de commande
select order_status, sum(p.payment_value) as payment_total, count( distinct o.order_id) as nombre_commandes
from {{ ref('stg_orders') }} o
join {{ ref('stg_order_payments') }} p using (order_id)
group by order_status
-- ici on considère que seuls les paiements effectifs comptent pour le chiffre d'affaires (delivered + shipped?) 
; 

-- nombre de commandes par client
--select customer_id, count(distinct order_id) as nombre_commandes
--from {{ ref('stg_orders') }}
--group by customer_id
--order by nombre_commandes desc
--;

select customer_id, count(distinct order_item_id) as lignes_par_commande
from {{ ref('stg_orders') }} o
join {{ ref('stg_order_items') }} i using (order_id)
group by customer_id
order by lignes_par_commande desc
;

-- combien de commandes ont plus d'une ligne, plus d'un paiement ou plus d'un avis 
select order_id, count(distinct order_item_id) as lignes_par_commande, max(order_item_id) as max_order_item_id
from {{ ref('stg_order_items') }}
group by order_id
having count(distinct order_item_id) > 1
;
-- détail pour une commande (semble être livrée de façon globale car un seul statut pour toute la commande)
select *
from {{ ref('stg_orders') }}
join {{ ref('stg_order_items') }} i using (order_id)
where order_id = '8272b63d03f5f79c56e9e4120aec44ef'
;
-- le nombre de commandes par mois. Le début (fin 2016) est très creux et la fin (sept-oct 2018) est tronquée.

-- nombre de commandes par jours, CA et panier moyen
select date(o.purchased_at) as jour,
       count(distinct o.order_id) as nombre_commandes,
       sum(p.payment_value) as chiffre_affaires,
       sum(p.payment_value)/count(distinct o.order_id) as panier_moyen
from {{ ref('stg_orders') }} o
join {{ ref('stg_order_payments') }} p using (order_id)
group by date(o.purchased_at)
order by jour
;
-- nombre de commandes par mois et par status.
select date_trunc(date(o.purchased_at), month) as mois, order_status,
       count(distinct order_id) as nombre_commandes,
       sum(p.payment_value) as chiffre_affaires
from {{ ref('stg_orders') }} o
join {{ ref('stg_order_payments') }} p using (order_id)
group by date_trunc(date(o.purchased_at), month), order_status
order by mois
;
-- est ce que mes jointures ne doublonnent pas les lignes (vérification des doublons)? 


-- créer une table de commandes consolidée (1e ligne avec clé unique order id)

{#

select *
from {{ ref('stg_order_payments') }} o
where o.order_id = 'c5bdd8ef3c0ec420232e668302179113'
-- les paiements sont groupés par order id (freight_value et price)

select * from {{ ref('stg_order_items') }} o
where o.order_id = 'c5bdd8ef3c0ec420232e668302179113'

select order_id, order_item_id, price, freight_value, order_id, payment_value
from {{ ref('stg_order_items') }} o
join  {{ ref('stg_order_payments') }} 
using (order_id)
limit 100
;

select distinct review_score
from {{ ref('stg_order_reviews') }}
limit 100
;
select *
from {{ ref('stg_order_payments') }} o
limit 100
;

select 'order_items' as source, count(distinct order_id) as nombre_commandes
from {{ ref('stg_order_items') }}

union all

select 'orders' as source, count(distinct order_id) as nombre_commandes
from {{ ref('stg_orders') }}
union all

select 'payments' as source, count(distinct order_id) as nombre_commandes
from {{ ref('stg_order_payments') }}
;

select *
from {{ ref('stg_order_items') }} o
limit 10

;

select *
from {{ ref('stg_orders') }} o
limit 10
;

select order_status, count(*)
from {{ ref('stg_orders') }} o
group by order_status
limit 10

-- quels est l'ordre des statuts des commandes ?
;



-- CA correct : payments seuls
select sum(payment_value) as payment_total from {{ ref('stg_order_payments') }}

union all

-- CA "naïf" : jointure directe orders × items × payments
select sum(p.payment_value) as payment_total
from {{ ref('stg_orders') }} o
join {{ ref('stg_order_items') }} i using (order_id)
join {{ ref('stg_order_payments') }} p using (order_id)
;
-- 16008872,12 20308134,71
select order_status, sum(p.payment_value) as payment_total, count( distinct o.order_id) as nombre_commandes
from {{ ref('stg_orders') }} o
join {{ ref('stg_order_payments') }} p using (order_id)
group by order_status
; 

"""
combien de commandes ont plus d'une ligne, plus d'un paiement ou plus d'un avis ;
combien de lignes par geolocation_zip_code_prefix (il y en a beaucoup) ;
combien de customer_unique_id différents pour combien de customer_id. Dans Olist, customer_id change à chaque commande, c'est un piège classique ;
la répartition de order_status (canceled, unavailable…) ;
le nombre de commandes par mois. Le début (fin 2016) est très creux et la fin (sept-oct 2018) est tronquée.
""" 
;
-- 1
select customer_id, count(distinct order_id) as commandes_plus_dune_ligne
from {{ ref('stg_orders') }}
group by customer_id
having count(*) > 1
;


-- Une seule ligne par commande : le dernier avis (avec ses dates created_at / answered_at)
select
    o.order_id,
    o.customer_id,
    o.order_status,
    o.purchased_at,
    r.review_id,
    r.review_score,
    r.review_message,
    r.created_at,
    r.answered_at
from (select * from {{ ref('stg_orders') }} o
where o.order_id = '0035246a40f520710769010f752e7507') o
left join {{ ref('stg_order_reviews') }} r using (order_id)
qualify row_number() over (
    partition by o.order_id
    order by r.created_at desc, r.answered_at desc, r.review_id desc
) = 1

-- ajouter review message traduit

-- nombre de commandes par jour, CA et panier moyen
select date(o.purchased_at) as jour,
       count(distinct o.order_id) as nombre_commandes,
       sum(p.payment_value) as chiffre_affaires,
       sum(p.payment_value)/count(distinct o.order_id) as panier_moyen
from {{ ref('stg_orders') }} o
join {{ ref('stg_order_payments') }} p using (order_id)
group by date(o.purchased_at)
order by jour
;

with calendrier as (
    select date_jour from {{ ref('dim_dates') }}
),
ventes as (
    select
        date(o.purchased_at) as date_jour,
        count(*)                       as nb_commandes,
        sum(chiffre_affaires)          as chiffre_affaires
    from {{ ref('fct_commandes') }} o
    where o.est_valide
    group by 1
)
select
    c.date_jour,
    coalesce(v.nb_commandes, 0)      as nb_commandes,
    coalesce(v.chiffre_affaires, 0)  as chiffre_affaires,
    safe_divide(v.chiffre_affaires, v.nb_commandes) as panier_moyen
from calendrier c
left join ventes v using (date_jour)

-- Regarder un exemple concret
select *
from {{ ref('stg_order_reviews') }}
where order_id in (
    select order_id
    from {{ ref('stg_order_reviews') }}
    group by order_id
    having count(*) > 1
)
order by order_id, created_at
limit 20
;
select *
from {{ ref('stg_order_reviews') }}
where order_id = '0035246a40f520710769010f752e7507'

#}

