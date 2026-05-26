{#
build_json_v2: Redshift-only alternative to build_json that uses Redshift's
native OBJECT() function instead of manual string concatenation. Benefits:
  - Strings are auto-escaped (no need to handle quotes or backslashes)
  - Booleans are stored as JSON booleans (true/false) not strings
  - Numbers are stored as JSON numbers not strings
  - Cleaner, more idiomatic SQL

Limitation: OBJECT() cannot accept datetime types. Do not include timestamp,
date, or time columns in data_types when using this macro — Redshift will
raise "OBJECT could not convert type date/timestamp to super".

For other adapters, use build_json instead.
#}

{%- macro build_json_v2(data_types) -%}
    {{ return(adapter.dispatch('build_json_v2', 'dbt_activity_schema')(data_types)) }}
{%- endmacro -%}


{%- macro default__build_json_v2(data_types) -%}
    {# Redshift-only — other adapters should use build_json instead.
       Returns null so disabled integration test models still compile. #}
    cast(null as {{ dbt.type_string() }})
{%- endmacro -%}


{%- macro redshift__build_json_v2(data_types) -%}
    {%- if data_types is not none -%}
    {%- set features = data_types.keys() -%}
    object(
        {% for feature in features -%}
        '{{feature}}', {{feature}}{%- if not loop.last -%},{%- endif %}
        {% endfor -%}
    )
    {%- else -%}
    object()
    {%- endif -%}
{%- endmacro -%}
