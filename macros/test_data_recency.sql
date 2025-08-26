{% macro test_data_recency(model, date_column, max_days_old=90) %}

select
    count(*) as stale_records_count
from {{ model }}
where {{ date_column }} < current_date() - {{ max_days_old }}

{% endmacro %}