"""
BigQuery operations for hospital readmission risk analytics.
"""

from google.cloud import bigquery
import os

class BigQueryClient:

    def __init__(self, project_id: str):
        self.project_id = project_id
        self._initialize_client()

    def _initialize_client(self) -> None:
        """Establish connection to BigQuery for readmission data processing."""
        try:
            if os.path.exists("./gcs/gcs_creds.json"):
                os.environ["GOOGLE_APPLICATION_CREDENTIALS"] = "./gcs/gcs_creds.json"
            self.client = bigquery.Client(project=self.project_id)
            print(f"✅ BigQuery client initialized for project: {self.project_id}")
        except Exception as e:
            print(f"❌ Error initializing BigQuery client: {e}")
            raise

    def query(self, sql: str) -> bigquery.table.RowIterator:
        """Execute analytics queries for hospital readmission insights."""
        try:
            job = self.client.query(sql)
            results = job.result()
            return results
        except Exception as e:
            print(f"Error running query: {e}")
            return None

    def create_dataset(self, dataset_id: str, location: str = "US") -> bool:
        """Create dataset for hospital readmission data layers (raw, staging, marts)."""
        try:
            # Handle both 'raw' and 'project.raw' formats
            if '.' not in dataset_id:
                full_dataset_id = f"{self.project_id}.{dataset_id}"
            else:
                full_dataset_id = dataset_id
                
            dataset = bigquery.Dataset(full_dataset_id)
            dataset.location = location
            self.client.create_dataset(dataset, exists_ok=True)
            print(f"✅ Dataset {full_dataset_id} created/verified")
            return True
        except Exception as e:
            print(f"❌ Error creating dataset {dataset_id}: {e}")
            return False

    def delete_dataset(self, dataset_id: str, delete_contents: bool = False) -> bool:
        """Remove analytics dataset when restructuring readmission data pipeline."""
        try:
            if '.' not in dataset_id:
                full_dataset_id = f"{self.project_id}.{dataset_id}"
            else:
                full_dataset_id = dataset_id
                
            self.client.delete_dataset(full_dataset_id, delete_contents=delete_contents)
            print(f"✅ Dataset {full_dataset_id} deleted")
            return True
        except Exception as e:
            print(f"❌ Error deleting dataset {dataset_id}: {e}")
            return False
            
    def list_datasets(self) -> list:
        """View available datasets in readmission analytics project."""
        try:
            datasets = self.client.list_datasets()
            return [dataset.dataset_id for dataset in datasets]
        except Exception as e:
            print(f"Error listing datasets: {e}")
            return []

    def populate_dataset(self, dataset_id: str, table_id: str, source: dict) -> None:
        """Load hospital data into analytics tables for downstream processing."""
        try:
            table_ref = self.client.dataset(dataset_id).table(table_id)
            job_config = bigquery.LoadJobConfig(source_format=source["format"])
            load_job = self.client.load_table_from_uri(source["uri"], table_ref, job_config=job_config)
            load_job.result()
            print(f"Table {table_id} populated successfully.")

        except Exception as e:
            print(f"Error populating table {table_id}: {e}")

    def create_external_table(self, dataset_id: str, table_id: str, source_uri: str, 
                             source_format: str = "PARQUET", autodetect: bool = True) -> bool:
        """Link GCS hospital data files to BigQuery for analytics processing."""
        try:
            if '.' not in dataset_id:
                full_table_id = f"{self.project_id}.{dataset_id}.{table_id}"
            else:
                full_table_id = f"{dataset_id}.{table_id}"
                
            table = bigquery.Table(full_table_id)
            
            external_config = bigquery.ExternalConfig(source_format)
            external_config.source_uris = [source_uri]
            external_config.autodetect = autodetect
            table.external_data_configuration = external_config
            
            table = self.client.create_table(table, exists_ok=True)
            print(f"✅ External table {table.table_id} created/verified")
            return True
            
        except Exception as e:
            print(f"❌ Error creating external table {table_id}: {e}")
            return False

    def list_tables(self, dataset_id: str) -> list:
        """View all tables in readmission analytics dataset."""
        try:
            if '.' not in dataset_id:
                full_dataset_id = f"{self.project_id}.{dataset_id}"
            else:
                full_dataset_id = dataset_id
                
            tables = self.client.list_tables(full_dataset_id)
            return [table.table_id for table in tables]
        except Exception as e:
            print(f"❌ Error listing tables in dataset {dataset_id}: {e}")
            return []

    def table_exists(self, dataset_id: str, table_id: str) -> bool:
        """Verify readmission data table availability before processing."""
        try:
            if '.' not in dataset_id:
                full_table_id = f"{self.project_id}.{dataset_id}.{table_id}"
            else:
                full_table_id = f"{dataset_id}.{table_id}"
                
            self.client.get_table(full_table_id)
            return True
        except Exception:
            return False

    def dataset_exists(self, dataset_id: str) -> bool:
        """Confirm analytics dataset is available for readmission processing."""
        try:
            if '.' not in dataset_id:
                full_dataset_id = f"{self.project_id}.{dataset_id}"
            else:
                full_dataset_id = dataset_id
                
            self.client.get_dataset(full_dataset_id)
            return True
        except Exception:
            return False

    def get_table_info(self, dataset_id: str, table_id: str) -> dict:
        """Retrieve metadata for hospital readmission data quality monitoring."""
        try:
            if '.' not in dataset_id:
                full_table_id = f"{self.project_id}.{dataset_id}.{table_id}"
            else:
                full_table_id = f"{dataset_id}.{table_id}"
                
            table = self.client.get_table(full_table_id)
            
            return {
                'table_id': table.table_id,
                'full_table_id': table.full_table_id,
                'num_rows': table.num_rows,
                'num_bytes': table.num_bytes,
                'created': table.created,
                'modified': table.modified,
                'table_type': table.table_type,
                'schema': [{'name': field.name, 'type': field.field_type, 'mode': field.mode} 
                          for field in table.schema]
            }
        except Exception as e:
            print(f"❌ Error getting table info for {table_id}: {e}")
            return {}