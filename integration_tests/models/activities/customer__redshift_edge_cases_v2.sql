{{
    config(
        enabled=target.name == 'redshift',
        tags=['redshift'],
        stream='customer_stream',
        data_types={
            'text_with_quotes': dbt.type_string(),
            'text_with_backslash': dbt.type_string(),
            'is_flagged': dbt_activity_schema.type_boolean(),
        }
    )
}}

-- Uses build_activity_redshift_v2 which calls OBJECT() for feature_json
-- construction instead of manual string concatenation.
-- Note: do not add datetime columns to data_types — OBJECT() cannot cast
-- datetime types to SUPER.

{% if target.name == 'redshift' %}

with base as (
    select *
    from {{ ref('redshift_edge_cases_source') }}
)
{{ dbt_activity_schema.build_activity_redshift_v2('base', null_columns=['anonymous_customer_id', 'revenue_impact', 'link']) }}

{% else %}

select null::varchar as placeholder where false

{% endif %}
