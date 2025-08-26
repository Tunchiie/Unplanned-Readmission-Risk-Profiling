#!/usr/bin/bash
# Hospital readmission risk analysis pipeline

set -e

echo "=== Starting Unplanned Readmission Risk Profiling Pipeline ==="

cd "$(dirname "$0")/.."

# Set Python and dbt executable paths
if [ -d ".venv" ]; then
    echo "Using virtual environment..."
    PYTHON=".venv/Scripts/python.exe"
    DBT=".venv/Scripts/dbt.exe"
elif [ -d "venv" ]; then
    echo "Using virtual environment..."
    PYTHON="venv/Scripts/python.exe"
    DBT="venv/Scripts/dbt.exe"
else
    PYTHON="python"
    DBT="dbt"
fi
if [ -f "utils/get_data.py" ]; then
    echo "Extracting hospital data..."
    $PYTHON utils/get_data.py
else
    echo "WARNING: Data extraction skipped - get_data.py not found"
fi

if [ -f "utils/setup_bigquery_tables.py" ]; then
    echo "Setting up BigQuery external tables..."
    $PYTHON utils/setup_bigquery_tables.py
else
    echo "WARNING: BigQuery setup skipped - setup script not found"
fi

if ! $DBT --version > /dev/null 2>&1; then
    echo "ERROR: dbt not installed. Install with: pip install dbt-bigquery"
    exit 1
fi

echo "Validating dbt configuration..."
$DBT debug
if [ $? -ne 0 ]; then
    echo "ERROR: dbt configuration invalid. Check profiles.yml and connection."
    exit 1
fi

echo "Installing dbt dependencies..."
$DBT deps
if [ $? -ne 0 ]; then
    echo "ERROR: Failed to install dbt packages."
    exit 1
fi

echo "Building hospital readmission risk models..."
$DBT run
if [ $? -ne 0 ]; then
    echo "ERROR: Model build failed. Check logs for details."
    exit 1
fi

echo "Validating data quality and business rules..."
$DBT test --store-failures
TEST_EXIT_CODE=$?

if [ $TEST_EXIT_CODE -eq 0 ]; then
    echo "Data quality validation passed"
elif [ $TEST_EXIT_CODE -eq 1 ]; then
    echo "WARNING: Data quality issues detected. Review test results in warehouse."
else
    echo "ERROR: Data validation failed to execute."
    exit 1
fi

echo "Generating documentation..."
$DBT docs generate > /dev/null 2>&1

echo "Hospital readmission risk analysis completed."
echo "Status: Models built | Data quality $([ $TEST_EXIT_CODE -eq 0 ] && echo "validated" || echo "issues detected")"