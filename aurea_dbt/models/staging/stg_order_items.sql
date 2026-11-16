with source as (

    select * from {{ source('aurea_raw', 'order_items') }}

),

renamed as (

    select
        -- identifiants
        order_id,
        cast(order_item_id as int64)           as order_item_id,
        product_id,
        seller_id,

        -- dates
        cast(shipping_limit_date as timestamp) as shipping_limit_at,

        -- montants : numeric pour éviter les erreurs d'arrondi du float
        cast(price as numeric)                 as price,
        cast(freight_value as numeric)         as freight_value

    from source

)

select * from renamed
