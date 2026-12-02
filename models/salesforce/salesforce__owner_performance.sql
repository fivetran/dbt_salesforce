with opportunity_aggregation_by_owner as (
    
    select *
    from {{ ref('int_salesforce__opportunity_aggregation_by_owner') }}  
), 

salesforce_user as (

    select *
    from {{ ref('stg_salesforce__user') }}
)

select 
    opportunity_aggregation_by_owner.*,
    salesforce_user.user_name as owner_name,
    salesforce_user.city as owner_city,
    salesforce_user.state as owner_state,
    coalesce({{ dbt_utils.safe_divide('coalesce(bookings_amount_closed_this_month, 0)', dbt_utils.safe_add(['bookings_amount_closed_this_month', 'lost_amount_this_month'])) }} * 100, 0) as win_percent_this_month,
    coalesce({{ dbt_utils.safe_divide('coalesce(bookings_amount_closed_this_quarter, 0)', dbt_utils.safe_add(['bookings_amount_closed_this_quarter', 'lost_amount_this_quarter'])) }} * 100, 0) as win_percent_this_quarter,
    coalesce({{ dbt_utils.safe_divide('coalesce(total_bookings_amount, 0)', dbt_utils.safe_add(['total_bookings_amount', 'total_lost_amount'])) }} * 100, 0) as total_win_percent
from opportunity_aggregation_by_owner
join salesforce_user 
    on salesforce_user.user_id = opportunity_aggregation_by_owner.owner_id