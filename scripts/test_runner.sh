#!/usr/bin/bash
# Validate hospital readmission risk data pipeline quality and business rules

set -e
cd "$(dirname "$0")/.."

echo "=== Hospital Readmission Risk Analysis Test Runner ==="

echo "Testing dbt connectivity..."
dbt debug
if [ $? -ne 0 ]; then
    echo "ERROR: dbt debug failed. Check your profiles.yml and connection."
    exit 1
fi

echo "Installing dependencies..."
dbt deps

echo "Compiling models..."
dbt compile
if [ $? -ne 0 ]; then
    echo "ERROR: dbt compilation failed."
    exit 1
fi

echo "Running models..."
dbt run --select staging
if [ $? -ne 0 ]; then
    echo "ERROR: Staging models failed to run."
    exit 1
fi

dbt run --select intermediate
if [ $? -ne 0 ]; then
    echo "ERROR: Intermediate models failed to run."
    exit 1
fi

dbt run --select marts
if [ $? -ne 0 ]; then
    echo "ERROR: Mart models failed to run."
    exit 1
fi

dbt test --select test_name:test_basic_data_integrity
if [ $? -ne 0 ]; then
    echo "ERROR: Basic data integrity test failed."
    exit 1
fi

dbt test --select staging --store-failures
STAGING_TEST_EXIT=$?

dbt test --select intermediate --store-failures
INTERMEDIATE_TEST_EXIT=$?

dbt test --select marts --store-failures
MARTS_TEST_EXIT=$?

dbt test --select tests --store-failures
CUSTOM_TEST_EXIT=$?

echo "=== Test Summary ==="
echo "Staging tests: $([ $STAGING_TEST_EXIT -eq 0 ] && echo "PASSED" || echo "FAILED")"
echo "Intermediate tests: $([ $INTERMEDIATE_TEST_EXIT -eq 0 ] && echo "PASSED" || echo "FAILED")"  
echo "Marts tests: $([ $MARTS_TEST_EXIT -eq 0 ] && echo "PASSED" || echo "FAILED")"
echo "Custom tests: $([ $CUSTOM_TEST_EXIT -eq 0 ] && echo "PASSED" || echo "FAILED")"

if [ $STAGING_TEST_EXIT -ne 0 ] || [ $INTERMEDIATE_TEST_EXIT -ne 0 ] || [ $MARTS_TEST_EXIT -ne 0 ] || [ $CUSTOM_TEST_EXIT -ne 0 ]; then
    echo "ALERT: Data quality issues detected. Review failed test tables in warehouse."
    exit 1
else
    echo "Hospital readmission risk pipeline validated successfully."
fi