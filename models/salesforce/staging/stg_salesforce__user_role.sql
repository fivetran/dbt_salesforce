--To disable this model, set the salesforce__user_role_enabled within your dbt_project.yml file to False.
{{ config(enabled=salesforce.is_table_enabled('UserRole', 'salesforce__user_role_enabled')) }}

{%- set source_table = {'source_name': 'salesforce', 'table_name': 'user_role'} -%}

with fields as (

    {{ salesforce.resolve_source_columns(staging_columns=salesforce.get_user_role_columns(), **source_table) }}
), 

final as (

    select
        _fivetran_deleted,
        cast(_fivetran_synced as {{ dbt.type_timestamp() }}) as _fivetran_synced,
        developer_name,
        cast(id as {{ dbt.type_string() }}) as user_role_id,
        name as user_role_name,
        opportunity_access_for_account_owner,
        parent_role_id,
        rollup_description

        {{ fivetran_utils.fill_pass_through_columns('salesforce__user_role_pass_through_columns') }}
        
    from fields
    where {{ salesforce.sync_mode_filter(**source_table) }}
)

select *
from final