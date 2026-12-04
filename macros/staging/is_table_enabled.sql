{% macro is_table_enabled(source_table_name, enabled_var) %}
{#
    Whether models that use an optional Salesforce table should run.
    1. The table's `*_enabled` variable, when you set it.
    2. Otherwise `salesforce__source_config`: disabled when the table's `name` is `<fivetran_not_synced>`.
       Reads the key for `salesforce_schema`, then the `salesforce` key, the same lookup as
       `resolve_source_columns` and `get_sync_mode`. Keys for other schemas are ignored.
    3. Otherwise enabled.
    Reads only variables, so it works at parse time in `config(enabled=...)`.
#}
{%- set var_value = var(enabled_var, none) -%}

{%- if var_value is not none -%}
    {# compare as a string so a quoted 'false' isn't truthy #}
    {%- set enabled = (var_value | string | lower) in ['true', '1'] -%}
{%- else -%}
    {# `or {}` covers keys present but empty in YAML #}
    {%- set full_config = var('salesforce__source_config', {}) or {} -%}
    {%- set source_config = full_config.get(var('salesforce_schema', 'salesforce')) or full_config.get('salesforce', {}) or {} -%}
    {%- set table_config = source_config.get(source_table_name, {}) or {} -%}
    {%- set enabled = not (table_config is mapping and table_config.get('name') == '<fivetran_not_synced>') -%}
{%- endif -%}

{{ return(enabled) }}
{%- endmacro %}
