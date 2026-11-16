with source as (

    select * from {{ source('aurea_raw', 'geolocation') }}

),

renamed as (

    select
        -- localisation : code postal en string sur 5 caractères
        lpad(cast(geolocation_zip_code_prefix as string), 5, '0') as zip_code_prefix,

        -- coordonnées GPS
        cast(geolocation_lat as float64)                          as latitude,
        cast(geolocation_lng as float64)                          as longitude,

        -- texte
        lower(trim(geolocation_city))                             as city,
        upper(trim(geolocation_state))                            as state

    from source

)

-- NB : plusieurs lignes par code postal, la déduplication se fera en intermediate
select * from renamed
