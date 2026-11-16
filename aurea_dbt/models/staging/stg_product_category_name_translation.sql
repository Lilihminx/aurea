with source as (

    select * from {{ source('aurea_raw', 'product_category_name_translation') }}

),

renamed as (

    -- l'en-tête du CSV n'a pas été détecté au chargement :
    -- colonnes nommées string_field_0/1 et ligne d'en-tête présente dans les données
    select
        trim(string_field_0) as product_category_name,
        trim(string_field_1) as product_category_name_english

    from source
    where string_field_0 != 'product_category_name'

)

select * from renamed
