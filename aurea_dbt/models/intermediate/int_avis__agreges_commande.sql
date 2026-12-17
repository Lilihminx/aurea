-- int_avis__agreges_commande.sql
select
    order_id,
    count(*)          as nb_avis,
    avg(review_score) as note_moyenne,
    min(review_score) as note_min,
    max(review_score) as note_max
from {{ ref('stg_order_reviews') }}
group by order_id