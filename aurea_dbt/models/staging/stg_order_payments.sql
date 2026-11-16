with source as (

    select * from {{ source('aurea_raw', 'order_payments') }}

),

renamed as (

    select
        -- identifiants
        order_id,
        cast(payment_sequential as int64)         as payment_sequential,

        -- texte : 'not_defined' est une valeur manquante déguisée
        nullif(lower(trim(payment_type)), 'not_defined') as payment_type,

        -- nombres
        cast(payment_installments as int64)       as payment_installments,
        cast(payment_value as numeric)            as payment_value

    from source

)

select * from renamed
