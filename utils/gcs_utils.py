"""
Cloud storage operations for hospital readmission data pipeline.
"""

import os
import pandas as pd
from io import BytesIO
from typing import Optional, List

class GCSClient:
    
    def __init__(self, credentials_path: str = "./gcs/gcs_creds.json"):
        """Initialize cloud storage client for readmission data processing."""
        self.client = None
        self.credentials_path = credentials_path
        self._initialize_client()
    
    def _initialize_client(self) -> bool:
        """Establish connection to Google Cloud Storage for hospital data."""
        try:
            if self.client is not None:
                return True
            
            from google.cloud import storage
            
            if os.path.exists(self.credentials_path):
                self.client = storage.Client.from_service_account_json(self.credentials_path)
                print(f"✅ GCS client initialized with credentials: {self.credentials_path}")
                return True
            else:
                print(f"❌ GCS credentials file not found: {self.credentials_path}")
                return False
                
        except ImportError as e:
            print(f"❌ Error importing google.cloud.storage: {e}")
            return False
        except Exception as e:
            print(f"❌ Error initializing GCS client: {e}")
            return False
            
    def _validate_bucket_name(self, bucket_name: str) -> bool:
        """Ensure readmission data bucket name meets cloud storage requirements."""
        if not bucket_name or not isinstance(bucket_name, str):
            print("❌ Invalid bucket name: must be a non-empty string")
            return False
        
        if len(bucket_name) < 3 or len(bucket_name) > 63:
            print(f"❌ Invalid bucket name length: {len(bucket_name)} (must be 3-63 characters)")
            return False
        
        return True

    def _validate_blob_name(self, blob_name: str) -> bool:
        """Validate hospital data file names for cloud storage compliance."""
        if not blob_name or not isinstance(blob_name, str):
            print("❌ Invalid blob name: must be a non-empty string")
            return False

        if len(blob_name) > 1024:
            print(f"❌ Invalid blob name length: {len(blob_name)} (must be ≤ 1024 characters)")
            return False

        return True

    def upload_to_gcs(self, bucket_name: str, blob_name: str, data: pd.DataFrame, 
                     file_format: str = "parquet", overwrite: bool = True) -> bool:
        """Store hospital readmission data in cloud storage for analytics processing."""
        if self.client is None:
            print("❌ GCS client not initialized")
            return False
            
        if not self._validate_bucket_name(bucket_name):
            return False
        if not self._validate_blob_name(blob_name):
            return False
        
        if data is None or data.empty:
            print("❌ Cannot upload empty DataFrame")
            return False
            
        try:
            bucket = self.client.bucket(bucket_name)
            blob = bucket.blob(blob_name)
            
            # Check if blob already exists
            if not overwrite and blob.exists():
                print(f"ℹ️  File already exists and overwrite=False: gs://{bucket_name}/{blob_name}")
                return True
            
            buffer = BytesIO()
            
            if file_format.lower() == "parquet":
                data.to_parquet(buffer, index=False)
                content_type = 'application/octet-stream'
            elif file_format.lower() == "csv":
                data.to_csv(buffer, index=False)
                content_type = 'text/csv'
            else:
                print(f"❌ Unsupported file format: {file_format}")
                return False
            
            buffer.seek(0)
            blob.upload_from_file(buffer, content_type=content_type)
            
            # Get file size for confirmation
            file_size = len(buffer.getvalue())
            print(f"✅ Uploaded {data.shape[0]} rows, {data.shape[1]} cols ({file_size:,} bytes) to gs://{bucket_name}/{blob_name}")
            return True
            
        except Exception as e:
            print(f"❌ Error uploading file to GCS: {e}")
            return False
        
    def blob_exists(self, bucket_name: str, blob_name: str) -> bool:
        """Verify readmission data file availability in cloud storage."""
        if self.client is None:
            print("❌ GCS client not initialized")
            return False
            
        if not self._validate_bucket_name(bucket_name):
            return False
        
        if not self._validate_blob_name(blob_name):
            return False
        
        try:
            bucket = self.client.bucket(bucket_name)
            blob = bucket.blob(blob_name)
            return blob.exists()
        except Exception as e:
            print(f"❌ Error checking blob existence: {e}")
            return False
            
    def list_blobs(self, bucket_name: str, prefix: Optional[str] = None) -> List[str]:
        """Inventory available hospital data files in cloud storage."""
        if self.client is None:
            print("❌ GCS client not initialized")
            return []
            
        if not self._validate_bucket_name(bucket_name):
            return []
        
        try:
            bucket = self.client.bucket(bucket_name)
            blobs = bucket.list_blobs(prefix=prefix)
            blob_names = [blob.name for blob in blobs]
            print(f"✅ Found {len(blob_names)} blobs in gs://{bucket_name}/{prefix or ''}")
            return blob_names
        except Exception as e:
            print(f"❌ Error listing blobs: {e}")
            return []
            
    def get_blob_info(self, bucket_name: str, blob_name: str) -> dict:
        """Retrieve metadata for hospital data files for processing validation."""
        if self.client is None:
            print("❌ GCS client not initialized")
            return {}
            
        if not self._validate_bucket_name(bucket_name) or not self._validate_blob_name(blob_name):
            return {}
        
        try:
            bucket = self.client.bucket(bucket_name)
            blob = bucket.blob(blob_name)
            
            if not blob.exists():
                print(f"❌ Blob does not exist: gs://{bucket_name}/{blob_name}")
                return {}
            
            # Refresh blob metadata
            blob.reload()
            
            return {
                'name': blob.name,
                'bucket': blob.bucket.name,
                'size': blob.size,
                'created': blob.time_created,
                'updated': blob.updated,
                'content_type': blob.content_type,
                'etag': blob.etag,
                'generation': blob.generation,
                'storage_class': blob.storage_class
            }
        except Exception as e:
            print(f"❌ Error getting blob info: {e}")
            return {}
            
    def download_to_dataframe(self, bucket_name: str, blob_name: str, file_format: str = "parquet") -> Optional[pd.DataFrame]:
        """Retrieve hospital readmission data from cloud storage for analysis."""
        if self.client is None:
            print("❌ GCS client not initialized")
            return None
            
        if not self._validate_bucket_name(bucket_name) or not self._validate_blob_name(blob_name):
            return None
        
        try:
            bucket = self.client.bucket(bucket_name)
            blob = bucket.blob(blob_name)
            
            if not blob.exists():
                print(f"❌ Blob does not exist: gs://{bucket_name}/{blob_name}")
                return None
            
            buffer = BytesIO()
            blob.download_to_file(buffer)
            buffer.seek(0)
            
            if file_format.lower() == "parquet":
                df = pd.read_parquet(buffer)
            elif file_format.lower() == "csv":
                df = pd.read_csv(buffer)
            else:
                print(f"❌ Unsupported file format: {file_format}")
                return None
            
            print(f"✅ Downloaded {df.shape[0]} rows, {df.shape[1]} cols from gs://{bucket_name}/{blob_name}")
            return df
            
        except Exception as e:
            print(f"❌ Error downloading blob: {e}")
            return None