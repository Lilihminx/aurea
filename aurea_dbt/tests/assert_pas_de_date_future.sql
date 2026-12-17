-- tests/assert_pas_de_date_future.sql
select * from {{ ref('fct_commandes') }}
where date(order_purchase_timestamp) > current_date()