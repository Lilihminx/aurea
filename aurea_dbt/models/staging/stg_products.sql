with source as (

    select * from {{ source('aurea_raw', 'products') }}

),

renamed as (

    select
        -- identifiants
        product_id,

        -- texte
        trim(product_category_name)                  as product_category_name,

        -- caractéristiques : correction de la faute "lenght" de la source
        cast(product_name_lenght as int64)           as product_name_length,
        cast(product_description_lenght as int64)    as product_description_length,
        cast(product_photos_qty as int64)            as product_photos_qty,

        -- dimensions
        cast(product_weight_g as int64)              as product_weight_g,
        cast(product_length_cm as int64)             as product_length_cm,
        cast(product_height_cm as int64)             as product_height_cm,
        cast(product_width_cm as int64)              as product_width_cm

    from source

)

select * from renamed
