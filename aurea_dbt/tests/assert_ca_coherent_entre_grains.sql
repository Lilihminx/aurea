-- tests/assert_ca_coherent_entre_grains.sql
with c as (select sum(chiffre_affaires) t from {{ ref('fct_commandes') }} where est_valide),
     l as (select sum(l.prix + l.frais_port) t
            from {{ ref('fct_lignes_commandes') }} l
           join {{ ref('fct_commandes') }} c using (order_id)
           where c.est_valide)
select * from c, l where abs(c.t - l.t) > 0.01