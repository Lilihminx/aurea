-- models/marts/dim_produits.sql
select
    p.product_id,
    coalesce(
        t.product_category_name_english,   -- 1. l'anglais si dispo
        p.product_category_name,           -- 2. sinon le portugais
        'non_renseigne'                    -- 3. sinon une valeur par défaut
    ) as categorie,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm,
    p.product_photos_qty
from {{ ref('stg_products') }} p
left join {{ ref('stg_product_category_name_translation') }} t
    on p.product_category_name = t.product_category_name