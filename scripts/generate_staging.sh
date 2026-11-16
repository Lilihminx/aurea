#!/usr/bin/env bash
# Génère un modèle staging stg_<table>.sql pour chaque table de la source aurea_raw.
# Les colonnes sont lues directement dans BigQuery via le package dbt-codegen.
# Les fichiers existants ne sont jamais écrasés.
#
# Usage (depuis aurea_dbt/) : ./scripts/generate_staging.sh

set -euo pipefail

SOURCE="aurea_raw"
OUT_DIR="models/staging"

TABLES=(
  customers
  geolocation
  order_items
  order_payments
  order_reviews
  orders
  product_category_name_translation
  products
  sellers
)

dbt deps --quiet

for table in "${TABLES[@]}"; do
  file="${OUT_DIR}/stg_${table}.sql"

  if [[ -f "$file" ]]; then
    echo "skip   $file (existe déjà)"
    continue
  fi

  if ! dbt run-operation codegen.generate_base_model --quiet \
      --args "{\"source_name\": \"${SOURCE}\", \"table_name\": \"${table}\"}" \
      > "$file"; then
    echo "ERREUR $table :"
    cat "$file"
    rm -f "$file"
    exit 1
  fi

  echo "créé   $file"
done
# Rendre le script exécutable
# chmod +x /Users/lili/Documents/Aurea_usecase/aurea_dbt/scripts/generate_staging.sh

