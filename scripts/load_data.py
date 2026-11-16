import os
from pathlib import Path

from google.cloud import bigquery


def required_env(name: str) -> str:
    value = os.getenv(name)
    if not value:
        raise RuntimeError(f"La variable d'environnement {name} est obligatoire")
    return value


PROJECT = required_env("AUREA_GCP_PROJECT")
DATASET = os.getenv("AUREA_BQ_DATASET", "aurea_raw")
client = bigquery.Client(project=PROJECT)

# create the dataset folder if it doesn't exist in BigQuery
dataset = bigquery.Dataset(f"{PROJECT}.{DATASET}")
dataset.location = "EU"  # ou "US", à choisir une fois pour toutes
client.create_dataset(dataset, exists_ok=True)

config = bigquery.LoadJobConfig(
    source_format=bigquery.SourceFormat.CSV, skip_leading_rows=1,
    autodetect=True, allow_quoted_newlines=True,
    write_disposition="WRITE_TRUNCATE")


path_data = Path(required_env("AUREA_DATA_PATH")).expanduser()

#print(path_data.exists(), path_data.is_dir())
#print(list(path_data.iterdir()))

files = sorted(path_data.glob("*.csv"))
print(f"{len(files)} fichier(s) trouvé(s)")

echecs = []
for f in files:
    table = f.stem.removeprefix("olist_").removesuffix("_dataset")
    try:
        with open(f, "rb") as fh:
            job = client.load_table_from_file(fh, f"{PROJECT}.{DATASET}.{table}", job_config=config)
            job.result()
        print(f"chargé : {table} ({job.output_rows} lignes)")
    except Exception as e:
        print(f"échec : {table} → {e}")
        echecs.append((table, e))

print(f"\nTerminé : {len(files) - len(echecs)} OK, {len(echecs)} en échec")
for table, e in echecs:
    print(f"  - {table} : {e}")