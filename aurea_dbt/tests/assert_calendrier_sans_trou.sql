-- tests/assert_calendrier_sans_trou.sql
with calendrier as (
    select
        count(distinct date_jour) as nb_jours,
        min(date_jour) as premiere_date,
        max(date_jour) as derniere_date
    from {{ ref('serie_commandes_jour') }}
)
select *
from calendrier
where nb_jours = 0
   or nb_jours != date_diff(derniere_date, premiere_date, day) + 1