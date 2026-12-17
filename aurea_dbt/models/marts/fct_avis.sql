-- models/marts/fct_avis.sql
select
    r.review_id,
    r.order_id,
    o.client_id,
    o.date_commande,
    r.review_score                                   as note,
    r.review_title                                    as titre,
    r.review_message                                  as message_pt,
    r.review_message is not null                      as a_commentaire,
    date(r.created_at)                                as date_avis,
    r.answered_at                                     as review_answer_timestamp,
    -- contexte de la commande, pour expliquer la note
    o.statut                                         as statut_commande,
    o.ecart_vs_prevu_j,
    o.ecart_vs_prevu_j > 0                           as livree_en_retard
from {{ ref('stg_order_reviews') }} r
left join {{ ref('fct_commandes') }} o using (order_id)