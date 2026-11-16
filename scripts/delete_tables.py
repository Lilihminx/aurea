from google.cloud import bigquery

PROJECT = "firm-capsule-509413-m7"
DATASET = "aurea_raw"
client = bigquery.Client(project=PROJECT)

table_ids = [f"{PROJECT}.{DATASET}.{t.table_id}" for t in client.list_tables(f"{PROJECT}.{DATASET}")]

if not table_ids:
    raise SystemExit(f"Aucune table dans {DATASET}, rien à supprimer.")

print(f"{len(table_ids)} table(s) BigQuery seront supprimées :")
for table_id in table_ids:
    print(f"  {table_id}")

confirmation = input("Pour confirmer la suppression, tapez SUPPRIMER : ")
if confirmation != "SUPPRIMER":
    raise SystemExit("Suppression annulée.")

for table_id in table_ids:
    client.delete_table(table_id, not_found_ok=True)
    print(f"Supprimée ou déjà absente : {table_id}")

print(f"Terminé : {len(table_ids)} table(s) traitée(s).")

# deleting dataset 
#client.delete_dataset(f"{PROJECT}.{DATASET}", delete_contents=True, not_found_ok=True)
#print(f"Dataset {DATASET} supprimé ou déjà absent.")