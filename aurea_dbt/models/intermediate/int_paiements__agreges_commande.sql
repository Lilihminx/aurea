-- int_paiements__agreges_commande.sql
select
    order_id,
    sum(payment_value)          as montant_paye,
    count(*)                    as nb_paiements,
    max(payment_installments)   as nb_echeances_max,
    array_agg(payment_type ignore nulls order by payment_value desc limit 1)[offset(0)]
                                as type_paiement_principal
from {{ ref('stg_order_payments') }}
group by order_id