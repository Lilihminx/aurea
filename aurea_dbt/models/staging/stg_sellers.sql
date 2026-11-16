with source as (

    select * from {{ source('aurea_raw', 'sellers') }}

),

renamed as (

    select
        -- identifiants
        seller_id,

        -- localisation : code postal en string sur 5 caractères
        lpad(cast(seller_zip_code_prefix as string), 5, '0') as zip_code_prefix,
        lower(trim(seller_city))                             as city,
        upper(trim(seller_state))                            as state

    from source

)

select * from renamed
