{% macro is_table_enabled(source_table_name, enabled_var) %}
{#
    Whether models that use an optional Salesforce table should run.
    1. The table's `*_enabled` variable, when you set it.
    2. Otherwise `salesforce__source_config`: enabled unless every schema that lists the table
       names it `<fivetran_not_synced>`.
    3. Otherwise enabled.
    Reads only variables, so it works at parse time in `config(enabled=...)`.
#}
{%- set var_value = var(enabled_var, none) -%}
{%- if var_value is not none -%}
    {%- if var_value is string -%}
        {{ return(var_value | lower == 'true') }}
    {%- endif -%}
    {{ return(var_value) }}
{%- endif -%}

{%- set full_config = var('salesforce__source_config', {}) or {} -%}
{%- set table_names = [] -%}
{%- for source_config in full_config.values() if source_config is mapping -%}
    {%- set table_config = source_config.get(source_table_name) -%}
    {%- if table_config is mapping -%}
        {%- do table_names.append(table_config.get('name')) -%}
    {%- endif -%}
{%- endfor -%}

{%- if table_names | length == 0 -%}
    {{ return(true) }}
{%- endif -%}
{{ return(table_names | reject('equalto', '<fivetran_not_synced>') | list | length > 0) }}
{%- endmacro %}
