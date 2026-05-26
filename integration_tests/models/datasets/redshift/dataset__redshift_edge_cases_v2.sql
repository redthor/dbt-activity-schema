{{
    config(
        enabled=target.name == 'redshift',
        tags=['redshift']
    )
}}

-- Tests that build_activity_redshift_v2 (OBJECT()-based) correctly stores and
-- retrieves text fields containing quotes/backslashes and boolean fields.
-- Expected output is identical to dataset__redshift_edge_cases.
-- Run on Redshift: dbt build --select tag:redshift

-- depends_on: {{ ref('output__redshift_edge_cases') }}

{% if target.name == 'redshift' %}

select
    CAST({{ dbt_activity_schema.schema_columns('customer_stream').customer }} AS varchar) as customer_id,
    CAST(attributes.text_with_quotes AS varchar) as text_with_quotes,
    CAST(attributes.text_with_backslash AS varchar) as text_with_backslash,
    CAST(attributes.is_flagged AS varchar) as is_flagged
from {{ ref('customer__redshift_edge_cases_v2') }}
order by customer_id

{% else %}

select null::varchar as placeholder where false

{% endif %}
