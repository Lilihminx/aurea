with source as (

    select * from {{ source('aurea_raw', 'order_reviews') }}

),

renamed as (

    select
        -- identifiants
        review_id,
        order_id,

        -- note de 1 à 5
        cast(review_score as int64)                 as review_score,

        -- texte libre : chaînes vides => null
        nullif(trim(review_comment_title), '')      as review_title,
        nullif(trim(review_comment_message), '')    as review_message,

        -- dates
        cast(review_creation_date as timestamp)     as created_at,
        cast(review_answer_timestamp as timestamp)  as answered_at

    from source

)

select * from renamed
