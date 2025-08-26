{% macro test_statistical_outliers(model, column_name, z_score_threshold=3) %}

with stats as (
    select
        avg({{ column_name }}) as mean_val,
        stddev({{ column_name }}) as stddev_val
    from {{ model }}
    where {{ column_name }} is not null
),

outlier_check as (
    select
        *,
        -- Calculate z-score for outlier detection
        abs({{ column_name }} - stats.mean_val) / stats.stddev_val as z_score
    from {{ model }}
    cross join stats
    where {{ column_name }} is not null
      and stats.stddev_val > 0
)

select *
from outlier_check
where z_score > {{ z_score_threshold }}

{% endmacro %}