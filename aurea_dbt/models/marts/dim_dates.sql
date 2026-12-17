-- models/marts/dim_dates.sql
with jours as (
    select date_jour
    from unnest(
        generate_date_array(
            date('{{ var("date_debut") }}'),
            date('{{ var("date_fin") }}'),
            interval 1 day
        )
    ) as date_jour
)
select
    date_jour,
    extract(year    from date_jour)               as annee,
    extract(quarter from date_jour)               as trimestre,
    extract(month   from date_jour)               as mois,
    date_trunc(date_jour, month)                  as premier_jour_mois,
    extract(isoweek from date_jour)               as semaine_iso,
    extract(dayofweek from date_jour)             as jour_semaine,   -- 1 = dimanche … 7 = samedi
    format_date('%A', date_jour)                  as nom_jour,       -- en anglais
    extract(dayofweek from date_jour) in (1, 7)   as est_weekend
from jours