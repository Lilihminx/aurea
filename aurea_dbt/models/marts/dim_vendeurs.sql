-- models/marts/dim_vendeurs.sql
select
    seller_id                   as vendeur_id,
    zip_code_prefix             as code_postal,
    city                        as ville,
    state                       as etat
from {{ ref('stg_sellers') }}