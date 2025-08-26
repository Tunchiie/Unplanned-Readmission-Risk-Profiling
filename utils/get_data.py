#!/usr/bin/env python3
"""Extracts hospital readmission data and uploads to GCS for analysis pipeline."""

import os
import sys
sys.path.append(os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

import pandas as pd
from glob import glob
from typing import List, Dict
from utils.gcs_utils import GCSClient

DATA_DIR = "./data"
BUCKET_NAME = "unplanned-readmission-risk"
GCS_PREFIX = "raw"

# Maps original CSV filenames to standardized GCS object names
FILE_MAPPING = {
    "hospitalGeneral - Sheet1.csv": "hospital_info",
    "unplanned_visits.csv": "unplanned_visits"
}


def load_csv_files(data_dir: str) -> List[Dict[str, any]]:
    """Extract hospital readmission data from CSV sources for analytics pipeline."""
    if not os.path.exists(data_dir):
        print(f"ERROR: Data directory not found: {data_dir}")
        return []
    
    csv_files = glob(os.path.join(data_dir, "*.csv"))
    if not csv_files:
        print(f"ERROR: No CSV files found in {data_dir}")
        return []
    
    print(f"Found {len(csv_files)} CSV files in {data_dir}")
    
    datasets = []
    
    for file_path in csv_files:
        try:
            filename = os.path.basename(file_path)
            print(f"\nLoading: {filename}")
            
            # Load all columns as strings to preserve original data
            df = pd.read_csv(file_path, low_memory=False, dtype=str)
            
            if df.empty:
                print(f"   WARNING: File is empty: {filename}")
                continue
                
            print(f"   SUCCESS: Loaded {df.shape[0]:,} rows, {df.shape[1]} columns")
            
            gcs_name = FILE_MAPPING.get(filename)
            if not gcs_name:
                # Generate standardized name if not in mapping
                gcs_name = os.path.splitext(filename)[0].lower().replace(" ", "_").replace("-", "_")
                print(f"   INFO: Using fallback GCS name: {gcs_name}")
            
            datasets.append({
                'filename': filename,
                'filepath': file_path,
                'dataframe': df,
                'gcs_name': gcs_name,
                'shape': df.shape
            })
            
        except Exception as e:
            print(f"   ERROR: Error loading {filename}: {e}")
            continue
    
    print(f"\nSUCCESS: Successfully loaded {len(datasets)} datasets")
    return datasets

def clean_data_minimal(datasets: List[Dict]) -> List[Dict]:
    """Apply data quality rules while maintaining readmission metrics integrity."""
    print("\nMinimal data cleaning (preserving data types for dbt)...")
    
    cleaned_datasets = []
    
    for dataset in datasets:
        try:
            df = dataset['dataframe'].copy()
            filename = dataset['filename']
            
            print(f"\nProcessing: {filename}")
            
            original_shape = df.shape
            
            # Remove completely empty rows only
            df = df.dropna(how='all')
            
            if original_shape != df.shape:
                print(f"   CLEANED: Removed {original_shape[0] - df.shape[0]} completely empty rows")
                print(f"   SHAPE: {original_shape} -> {df.shape}")
            else:
                print(f"   SUCCESS: No empty rows found")
            
            null_counts = df.isnull().sum()
            columns_with_nulls = null_counts[null_counts > 0]
            if len(columns_with_nulls) > 0:
                print(f"   INFO: Columns with nulls: {len(columns_with_nulls)}/{len(df.columns)}")
                print(f"   INFO: Total null values: {null_counts.sum():,}")
            
            dataset['dataframe'] = df
            dataset['shape'] = df.shape
            cleaned_datasets.append(dataset)
            
            print(f"   SUCCESS: Ready for upload (all columns preserved as strings)")
            
        except Exception as e:
            print(f"   ERROR: Error processing {dataset['filename']}: {e}")
            continue
    
    return cleaned_datasets

def upload_to_gcs(datasets: List[Dict], gcs_client: GCSClient, bucket_name: str, prefix: str) -> bool:
    """Deploy readmission data to cloud infrastructure for enterprise analytics."""
    print(f"\nUploading to GCS bucket: gs://{bucket_name}/{prefix}/")
    
    success_count = 0
    
    for dataset in datasets:
        try:
            df = dataset['dataframe']
            gcs_name = dataset['gcs_name']
            blob_name = f"{prefix}/{gcs_name}.parquet"
            
            print(f"\nUploading: {dataset['filename']} -> {blob_name}")
            print(f"   DATA: {df.shape[0]:,} rows, {df.shape[1]} columns")
            
            if gcs_client.upload_to_gcs(bucket_name, blob_name, df, file_format="parquet"):
                success_count += 1
                
                # Verify successful upload
                if gcs_client.blob_exists(bucket_name, blob_name):
                    blob_info = gcs_client.get_blob_info(bucket_name, blob_name)
                    if blob_info:
                        print(f"   SUCCESS: Verified: {blob_info['size']:,} bytes")
            else:
                print(f"   ERROR: Upload failed for {dataset['filename']}")
                
        except Exception as e:
            print(f"   ERROR: Error uploading {dataset['filename']}: {e}")
            continue
    
    print(f"\nUpload summary: {success_count}/{len(datasets)} files uploaded successfully")
    return success_count == len(datasets)

def main() -> bool:
    """Run complete data ingestion workflow for readmission risk analysis."""
    print("Data Loading and Upload Process")
    print("=" * 50)
    print(f"Data directory: {DATA_DIR}")
    print(f"GCS bucket: gs://{BUCKET_NAME}/{GCS_PREFIX}/")
    print(f"Strategy: Load as strings, transform in dbt")
    print("=" * 50)
    
    try:
        datasets = load_csv_files(DATA_DIR)
        if not datasets:
            print("ERROR: No datasets loaded. Exiting.")
            return False
        
        cleaned_datasets = clean_data_minimal(datasets)
        if not cleaned_datasets:
            print("ERROR: No datasets passed cleaning. Exiting.")
            return False
        
        print("\nInitializing GCS client...")
        gcs_client = GCSClient()
        if gcs_client.client is None:
            print("ERROR: Failed to initialize GCS client. Exiting.")
            return False
        
        upload_success = upload_to_gcs(cleaned_datasets, gcs_client, BUCKET_NAME, GCS_PREFIX)
        
        if upload_success:
            print("\n" + "=" * 50)
            print("SUCCESS: Data loading and upload completed successfully!")
            print("\nNext steps:")
            print("   1. Run 'python scripts/setup_bigquery_tables.py' to create external tables")
            print("   2. Update dbt staging models to handle data type conversions")
            print("   3. Run 'dbt run' to create properly typed staging models")
            print("=" * 50)
            return True
        else:
            print("\nERROR: Some uploads failed. Check logs above for details.")
            return False
            
    except Exception as e:
        print(f"ERROR: Process failed with error: {e}")
        return False

if __name__ == "__main__":
    success = main()
    sys.exit(0 if success else 1)