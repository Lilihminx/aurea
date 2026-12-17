with calendrier as (
    select date_jour from {{ ref('dim_dates') }}
),
ventes as (
    select
        date(order_purchase_timestamp) as date_jour,
        count(*)                       as nb_commandes,
        sum(chiffre_affaires)          as chiffre_affaires
    from {{ ref('fct_commandes') }}
    where est_valide
    group by 1
)
select
    c.date_jour,
    coalesce(v.nb_commandes, 0)      as nb_commandes,
    coalesce(v.chiffre_affaires, 0)  as chiffre_affaires,
    safe_divide(v.chiffre_affaires, v.nb_commandes) as panier_moyen
from calendrier c
left join ventes v using (date_jour)