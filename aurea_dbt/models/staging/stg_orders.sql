with source as (

    select * from {{ source('aurea_raw', 'orders') }}

),

renamed as (

    select
        -- identifiants : restent en string, pas de renommage
        order_id,
        customer_id,

        -- texte : on garde tel quel (déjà en minuscules dans Olist)
        order_status,

        -- dates : typage explicite + convention "_at" pour les timestamps
        cast(order_purchase_timestamp as timestamp)      as purchased_at,
        cast(order_approved_at as timestamp)             as approved_at,
        cast(order_delivered_carrier_date as timestamp)  as shipped_at,
        cast(order_delivered_customer_date as timestamp) as delivered_at,
        cast(order_estimated_delivery_date as timestamp) as estimated_delivery_at

    from source

)

select * from renamed