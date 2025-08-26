#!/usr/bin/env python3
"""BigQuery external table setup for Unplanned Readmission Risk Profiling project."""

import sys
import os
sys.path.append(os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

from utils.bq_utils import BigQueryClient

PROJECT_ID = "unplanned-readmission-risk"
DATASET_ID = "raw"
GCS_BUCKET = "unplanned-readmission-risk"

# External table configuration mapping to GCS Parquet files
EXTERNAL_TABLES_CONFIG = [
    {
        "table_id": "hospital_info",
        "source_uri": f"gs://{GCS_BUCKET}/raw/hospital_info.parquet",
        "description": "General hospital information and quality metrics"
    },
    {
        "table_id": "unplanned_visits", 
        "source_uri": f"gs://{GCS_BUCKET}/raw/unplanned_visits.parquet",
        "description": "Hospital readmission data with patient return metrics"
    }
]

def setup_dataset(bq_client: BigQueryClient) -> bool:
    """Initialize readmission data warehouse layer for analytics processing."""
    print(f"Setting up dataset '{DATASET_ID}'...")
    
    if bq_client.dataset_exists(DATASET_ID):
        print(f"INFO: Dataset '{DATASET_ID}' already exists")
        return True
    
    return bq_client.create_dataset(DATASET_ID)

def create_external_tables(bq_client: BigQueryClient) -> bool:
    """Link hospital readmission data sources to BigQuery analytics platform."""
    print(f"Creating external tables...")
    success_count = 0
    
    for config in EXTERNAL_TABLES_CONFIG:
        table_id = config["table_id"]
        source_uri = config["source_uri"]
        
        print(f"\\nProcessing table: {table_id}")
        print(f"   Source: {source_uri}")
        
        if bq_client.table_exists(DATASET_ID, table_id):
            print(f"INFO: Table '{table_id}' already exists")
            success_count += 1
            continue
            
        # Create external table with auto-detected Parquet schema
        if bq_client.create_external_table(DATASET_ID, table_id, source_uri):
            success_count += 1
        else:
            print(f"ERROR: Failed to create table '{table_id}'")
    
    return success_count == len(EXTERNAL_TABLES_CONFIG)

def verify_tables(bq_client: BigQueryClient) -> bool:
    """Validate readmission data table connectivity and data availability."""
    print(f"\\nVerifying tables...")
    
    tables = bq_client.list_tables(DATASET_ID)
    print(f"Found {len(tables)} tables in '{DATASET_ID}' dataset:")
    for table in tables:
        print(f"   • {table}")
    
    print(f"\\nTesting table access...")
    success_count = 0
    
    for config in EXTERNAL_TABLES_CONFIG:
        table_id = config["table_id"]
        
        try:
            table_info = bq_client.get_table_info(DATASET_ID, table_id)
            if table_info:
                print(f"   SUCCESS: {table_id}: {table_info.get('num_rows', 'Unknown')} rows")
                success_count += 1
            else:
                print(f"   ERROR: {table_id}: Could not get table info")
                
        except Exception as e:
            print(f"   ERROR: {table_id}: Error accessing table - {e}")
    
    return success_count == len(EXTERNAL_TABLES_CONFIG)

def run_test_queries(bq_client: BigQueryClient) -> None:
    print(f"\\nRunning test queries...")
    
    test_queries = [
        {
            "name": "Hospital count by state",
            "sql": f"""
                SELECT state, COUNT(*) as hospital_count 
                FROM `{PROJECT_ID}.{DATASET_ID}.hospital_info` 
                GROUP BY state 
                ORDER BY hospital_count DESC 
                LIMIT 5
            """
        },
        {
            "name": "Readmission measures by type",
            "sql": f"""
                SELECT measureId, COUNT(*) as measure_count 
                FROM `{PROJECT_ID}.{DATASET_ID}.unplanned_visits` 
                GROUP BY measureId 
                ORDER BY measure_count DESC 
                LIMIT 5
            """
        }
    ]
    
    for query_info in test_queries:
        try:
            print(f"\\n   Running: {query_info['name']}")
            results = bq_client.query(query_info['sql'])
            
            if results:
                for i, row in enumerate(results):
                    if i < 3:
                        print(f"     {dict(row)}")
                    elif i == 3:
                        print(f"     ... ({results.total_rows} total rows)")
                        break
            else:
                print(f"     ERROR: Query failed")
                
        except Exception as e:
            print(f"     ERROR: Query error: {e}")

def main():
    print("BigQuery External Tables Setup")
    print("=" * 50)
    print(f"Project: {PROJECT_ID}")
    print(f"Dataset: {DATASET_ID}")
    print(f"GCS Bucket: gs://{GCS_BUCKET}/raw/")
    print("=" * 50)
    
    try:
        bq_client = BigQueryClient(PROJECT_ID)
        
        if not setup_dataset(bq_client):
            print("ERROR: Failed to create dataset. Exiting.")
            return False
        
        if not create_external_tables(bq_client):
            print("ERROR: Failed to create all external tables. Exiting.")
            return False
        
        if not verify_tables(bq_client):
            print("ERROR: Failed to verify all tables. Some tables may not be accessible.")
            return False
        
        run_test_queries(bq_client)
        
        return True
        
    except Exception as e:
        print(f"ERROR: Setup failed with error: {e}")
        return False

if __name__ == "__main__":
    success = main()
    sys.exit(0 if success else 1)