-- models/marts/dim_clients.sql
-- Un même client (customer_unique_id) a un customer_id différent par commande,
-- donc plusieurs lignes dans stg_customers : on n'en garde qu'une.
with clients as (
    select
        customer_unique_id                as client_id,
        zip_code_prefix                   as code_postal,
        city                              as ville,
        state                             as etat
    from {{ ref('stg_customers') }}
    qualify row_number() over (partition by customer_unique_id order by customer_id) = 1
),
activite as (
    select
        client_id,
        count(*)            as nb_commandes,
        min(date_commande)  as date_premiere_commande,
        max(date_commande)  as date_derniere_commande
    from {{ ref('fct_commandes') }}
    group by client_id
)
select
    c.*,
    a.nb_commandes,
    a.date_premiere_commande,
    a.date_derniere_commande,
    a.nb_commandes > 1 as est_recurrent
from clients c
left join activite a using (client_id)