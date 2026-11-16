with source as (

    select * from {{ source('aurea_raw', 'customers') }}

),

renamed as (

    select
        -- identifiants
        customer_id,
        customer_unique_id,

        -- localisation : le code postal est un identifiant, pas un nombre
        -- (BigQuery l'a chargé en entier et a perdu les zéros de tête)
        lpad(cast(customer_zip_code_prefix as string), 5, '0') as zip_code_prefix,
        lower(trim(customer_city))                             as city,
        upper(trim(customer_state))                            as state

    from source

)

select * from renamed
