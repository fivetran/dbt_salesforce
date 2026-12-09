# dbt_salesforce v2.7.0-a1

[PR #100](https://github.com/fivetran/dbt_salesforce/pull/100) includes the following updates:

## Schema/Data Change
**1 total change • 0 possible breaking changes**

| Data Model(s) | Change type | Old | New | Notes |
| ------------- | ----------- | --- | --- | ----- |
| stg_salesforce__account<br>stg_salesforce__campaign<br>stg_salesforce__campaign_member<br>stg_salesforce__contact<br>stg_salesforce__event<br>stg_salesforce__lead<br>stg_salesforce__opportunity<br>stg_salesforce__opportunity_line_item<br>stg_salesforce__order<br>stg_salesforce__product_2<br>stg_salesforce__task<br>stg_salesforce__user<br>stg_salesforce__user_role | Changed field/model | In soft delete mode, rows marked `_fivetran_deleted` were kept unless Salesforce's `is_deleted` was also true. | In soft delete (`Legacy`) mode, rows marked `_fivetran_deleted` are removed. | Downstream models no longer include records that Fivetran marked as deleted. This also applies when `fivetran_packages_using_introspective_queries` is true. |

## Feature Update
- **Adds the `salesforce__source_config` variable**: Replaces the live-schema check (`adapter.get_columns_in_relation`) that staging and daily history models ran at every `dbt run` and `dbt compile`. Use it to declare renamed columns, fields your connection doesn't sync, and your sync mode, for each table.
  - Key the config by connection schema name, or by `salesforce` or `salesforce_history`. Table keys are Salesforce object names (for example, `OpportunityLineItem`).
  - Add an entry only for a column that's renamed or not synced. Everything else keeps its standard name.
  - If your connection syncs a field under a non-standard name and you don't declare it, the build fails with a column-not-found error instead of resolving it automatically.
  - Set `sync_mode` for each source or table so staging models filter deleted or inactive rows with the column your [Fivetran sync mode](https://fivetran.com/docs/core-concepts/sync-modes) adds: `Legacy` (soft delete, the default) filters on `_fivetran_deleted`, `History` filters on `_fivetran_active`, and `Live` keeps every row. Metadata columns your sync mode doesn't add are null. Other values cause a compile error.
  - See [Configure `salesforce__source_config`](https://github.com/fivetran/dbt_salesforce/blob/main/README.md#configure-salesforce__source_config) in the README for the format and an example.
- **Optional tables from `salesforce__source_config`**: If you don't set a table's `*_enabled` variable, the package checks `salesforce__source_config`. A table whose `name` is `<fivetran_not_synced>` is disabled, along with the models and joins that depend on it.
  - Applies to `Campaign`, `CampaignMember`, `Event`, `Lead`, `OpportunityLineItem`, `Order`, `Product2`, `RecordType`, `Task`, and `UserRole`.
  - The `*_enabled` variables still take priority when you set them. A table that isn't listed in `salesforce__source_config` stays enabled.
  - The package reads the key for your `salesforce_schema`, or the `salesforce` key. Entries for other schemas are ignored.

## Under the Hood
- **Table identifier variables use Salesforce API names**: Identifier variables now use Salesforce API casing (for example, `salesforce_CampaignMember_identifier`). The snake_case names (for example, `salesforce_campaign_member_identifier`) still work.
- **Source names in source yml**: Moves the Salesforce API names from the staging models and `get_*_columns` macros to `src_salesforce.yml` and `src_salesforce_history.yml`. The names now live in one place and appear in `manifest.json`.
  - Each table has `config.meta.source_table_name` (for example, `OpportunityLineItem`), which is its `salesforce__source_config` key. History tables use the object they come from (for example, `Account`).
  - Each Salesforce field has `config.meta.source_column_name` (for example, `RecordTypeId`). Fivetran system columns (`_fivetran_*`) and pass-through columns have none and use their own name.
- **Quickstart non-essential tables**: Adds `non_essential_tables` to `quickstart.yml` for the upcoming Quickstart format. `table_variables` stays until Quickstart reads the new list.

# dbt_salesforce v2.6.1

[PR #98](https://github.com/fivetran/dbt_salesforce/pull/98) includes the following updates:

## Under the Hood
- **Formula field materialization variable for Quickstart**: Adds the Formula Field Model Materialization variable (`view` or `table`, default `view`) to `quickstart.yml`. It sets how the Salesforce formula field models are materialized in Quickstart.

# dbt_salesforce v2.6.0

[PR #103](https://github.com/fivetran/dbt_salesforce/pull/103) includes the following updates:

## Schema/Data Change
**5 total changes • 2 possible breaking changes**

| Data Model(s) | Change type | Old | New | Notes |
| ------------- | ----------- | --- | --- | ----- |
| salesforce__owner_performance<br>salesforce__manager_performance<br>salesforce__sales_snapshot<br>(Breaking) | Changed field/model | `pipeline_created_forecast_amount_this_month`, `pipeline_created_forecast_amount_this_quarter`, and `total_pipeline_forecast_amount` were 100 times too large, because `probability` (stored from 0 to 100) was not divided by 100. | Forecast amounts are the opportunity amount times `probability / 100`. | Expect these values to drop by a factor of 100. If you divide by 100 downstream to work around this, remove that step. |
| stg_salesforce__opportunity<br>salesforce__opportunity_enhanced<br>salesforce__owner_performance<br>salesforce__sales_snapshot<br>(Breaking) | Changed field/model | `days_since_created` and `days_to_close` were negative, and so were `avg_days_open` and `avg_days_to_close`. | These values now count forward from the created date, so they are positive. | If you flip the sign downstream to work around this, remove that step. |
| salesforce__owner_performance | Changed field/model | `win_percent_this_month`, `win_percent_this_quarter`, and `total_win_percent` showed 0 for owners with won opportunities but no lost ones. | These owners now show 100. A missing won or lost amount counts as 0. | Owners with only lost opportunities still show 0. |
| salesforce__manager_performance | Changed field/model | `win_percent_this_month`, `win_percent_this_quarter`, and `total_win_percent` could be wrong when some of a manager's reports had no won or no lost opportunities, going above 100 or dropping to 0. | Win percent stays between 0 and 100 and is never null. | Managers whose reports have only lost opportunities still show 0. |
| salesforce__sales_snapshot | Changed field/model | `win_percent_this_month`, `win_percent_this_quarter`, and `total_win_percent` were null whenever there were no won opportunities or no lost opportunities in that time frame. | Win percent is null only when nothing closed in that time frame. | The owner and manager models show 0 instead of null when nothing closed. |

## Contributors
- [@porkedchop](https://github.com/porkedchop) ([PR #92](https://github.com/fivetran/dbt_salesforce/pull/92))

# dbt_salesforce v2.5.0

[PR #101](https://github.com/fivetran/dbt_salesforce/pull/101) includes the following updates:

## Feature Update
- **Breaking change**: Raises the minimum dbt version to 1.10.0.

## Under the Hood
- Updates yml column documentation to match model output.

# dbt_salesforce v2.4.1

[PR #88](https://github.com/fivetran/dbt_salesforce/pull/88) includes the following updates:

## Feature Updates
- Adds DuckDB as a supported destination.


# dbt_salesforce v2.4.0
This release includes the following updates:

> The `account`, `campaign`, `contact`, and `opportunity` daily history models, and their related variables, are not currently available in Quickstart.

## Schema/Data Change (--full-refresh required after upgrading)
**1 total change • 1 possible breaking change**

| Data Model(s) | Change type | Old | New | Notes |
| ------------- | ----------- | --- | --- | ----- |
| `stg_salesforce__account_history`<br>`stg_salesforce__contact_history`<br>`stg_salesforce__opportunity_history` | Removed model | | | BREAKING: Run `--full-refresh` on the three daily history models after upgrading.<br><br>`salesforce__account_daily_history`, `salesforce__contact_daily_history`, and `salesforce__opportunity_daily_history` now read directly from the `salesforce_history` sources, matching the `salesforce__campaign_daily_history` pattern |

## Bug Fix
- Fixes an issue in `salesforce__account_daily_history`, `salesforce__campaign_daily_history`, `salesforce__contact_daily_history`, and `salesforce__opportunity_daily_history` where a record that remained current but hadn't changed recently could stop receiving new daily rows on incremental runs. Currently active records now continue to receive a daily row regardless of how recently they last changed. Requires `--full-refresh` to backfill any rows that were previously missing.

## Feature Update
- Adds a configurable `lookback_window` variable (default 1 day) to `salesforce__account_daily_history`, `salesforce__campaign_daily_history`, `salesforce__contact_daily_history`, and `salesforce__opportunity_daily_history`. Each incremental run now reprocesses the last `lookback_window` days in addition to any new dates, so a corrected or backfilled history record landing within that window is picked up automatically instead of requiring a `--full-refresh`.

# dbt_salesforce v2.3.0

[PR #84](https://github.com/fivetran/dbt_salesforce/pull/84) includes the following updates:

## Schema/Data Change
**5 total changes • 0 possible breaking changes**

| Data Model(s) | Change type | Old | New | Notes |
| ---------- | ----------- | -------- | -------- | ----- |
| `salesforce__campaign_performance` | New model | — | One row per campaign | Requires the `campaign` source table. Conditionally joins `campaign_member` and `record_type`. |
| `salesforce__campaign_daily_history` | New model | — | One row per campaign per day | Disabled by default. Requires Salesforce History Mode and `salesforce__campaign_history_enabled: true`. |
| `salesforce__opportunity_enhanced` | New column | — | `opportunity_record_type_name` | Conditionally populated when `salesforce__record_type_enabled: true`. Joins `record_type` filtered to `sobject_type = 'Opportunity'`. |
| `stg_salesforce__campaign`<br>`stg_salesforce__campaign_member`<br>`stg_salesforce__campaign_member` | New staging models |  |  | Upstream models of `salesforce__campaign_performance`. |

## Feature Update
- Adds support for `salesforce__campaign_pass_through_columns` to pass custom campaign fields through to `salesforce__campaign_performance`. See the [README](https://github.com/fivetran/dbt_salesforce/blob/main/README.md#adding-passthrough-columns) for configuration details.

# dbt_salesforce v2.2.0

[PR #81](https://github.com/fivetran/dbt_salesforce/pull/81) includes the following updates:

## Documentation
- Updates README with standardized Fivetran formatting.

## Under the Hood
- In the `quickstart.yml` file:
  - Adds `supported_vars` for Quickstart UI customization.

# dbt_salesforce v2.1.0

[PR #80](https://github.com/fivetran/dbt_salesforce/pull/80) includes the following updates:

## Features
  - Increases the required dbt version upper limit to v3.0.0

# dbt_salesforce v2.0.0

[PR #67](https://github.com/fivetran/dbt_salesforce/pull/67) includes the following updates:

## Breaking Changes

### Source Package Consolidation
- Removed the dependency on the `fivetran/salesforce_source` package.
  - All functionality from the source package has been merged into this transformation package for improved maintainability and clarity.
  - If you reference `fivetran/salesforce_source` in your `packages.yml`, you must remove this dependency to avoid conflicts.
  - Any source overrides referencing the `fivetran/salesforce_source` package will also need to be removed or updated to reference this package.
  - Update any salesforce_source-scoped variables to be scoped to only under this package. See the [README](https://github.com/fivetran/dbt_salesforce/blob/main/README.md#change-the-build-schema) for how to configure the build schema of staging models.
- As part of the consolidation, vars are no longer used to reference staging models, and only sources are represented by vars. Staging models are now referenced directly with `ref()` in downstream models.

### dbt Fusion Compatibility Updates
- Updated package to maintain compatibility with dbt-core versions both before and after v1.10.6, which introduced a breaking change to multi-argument test syntax (e.g., `unique_combination_of_columns`).
- Temporarily removed unsupported tests to avoid errors and ensure smoother upgrades across different dbt-core versions. These tests will be reintroduced once a safe migration path is available.
  - Removed all `dbt_utils.unique_combination_of_columns` tests.
  - Moved `loaded_at_field: _fivetran_synced` under the `config:` block in `src_salesforce.yml` and `src_salesforce_history.yml`.

### Under the Hood
- Updated conditions in `.github/workflows/auto-release.yml`.
- Added `.github/workflows/generate-docs.yml`.

# dbt_salesforce v1.3.0

[PR #65](https://github.com/fivetran/dbt_salesforce/pull/65) includes the following updates:

## Breaking Change for dbt Core < 1.9.6

> *Note: This is not relevant to Fivetran Quickstart users.*

Migrated `freshness` from a top-level source property to a source `config` in alignment with [recent updates](https://github.com/dbt-labs/dbt-core/issues/11506) from dbt Core ([Salesforce Source v1.2.0](https://github.com/fivetran/dbt_salesforce_source/releases/tag/v1.2.0)). This will resolve the following deprecation warning that users running dbt >= 1.9.6 may have received:

```
[WARNING]: Deprecated functionality
Found `freshness` as a top-level property of `salesforce` in file
`models/src_salesforce.yml`. The `freshness` top-level property should be moved
into the `config` of `salesforce`.
```

**IMPORTANT:** Users running dbt Core < 1.9.6 will not be able to utilize freshness tests in this release or any subsequent releases, as older versions of dbt will not recognize freshness as a source `config` and therefore not run the tests.

If you are using dbt Core < 1.9.6 and want to continue running Salesforce freshness tests, please elect **one** of the following options:
  1. (Recommended) Upgrade to dbt Core >= 1.9.6
  2. Do not upgrade your installed version of the `salesforce` package. Pin your dependency on v1.2.1 in your `packages.yml` file.
  3. Utilize a dbt [override](https://docs.getdbt.com/reference/resource-properties/overrides) to overwrite the package's `salesforce` source and apply freshness via the previous release top-level property route. This will require you to copy and paste the entirety of the previous release `src_salesforce.yml` file and add an `overrides: salesforce_source` property.

## Under the Hood
- Updates to ensure integration tests use latest version of dbt.

# dbt_salesforce v1.2.1
This release includes the following updates:

## Under the Hood
- Prepends `materialized` configs in the package's `dbt_project.yml` file with `+` to improve compatibility with the newer versions of dbt-core starting with v1.10.0. ([PR #62](https://github.com/fivetran/dbt_salesforce/pull/62))
- Updates the package maintainer pull request template. ([PR #63](https://github.com/fivetran/dbt_salesforce/pull/63))

## Contributors
- [@b-per](https://github.com/b-per) ([PR #62](https://github.com/fivetran/dbt_salesforce/pull/62))

# dbt_salesforce v1.2.0
This release includes the following updates:

## Quickstart Fixes
- Fixed casing syntax in `quickstart.yml` to match the default options in the Salesforce connector schema tab. Source tables are now in upper case, and snake casing is updated to camel casing. ([#61](https://github.com/fivetran/dbt_salesforce/pull/61))

## Documentation
- Added Quickstart model counts to README. ([#59](https://github.com/fivetran/dbt_salesforce/pull/59))
- Corrected references to connectors and connections in the README. ([#59](https://github.com/fivetran/dbt_salesforce/pull/59))
- Moved badges at top of the README below the H1 header to be consistent with popular README formats. ([#61](https://github.com/fivetran/dbt_salesforce/pull/61))

# dbt_salesforce v1.1.1
[PR #56](https://github.com/fivetran/dbt_salesforce/pull/56) includes the following updates:
## Bugfix
- Updated the logic for model `int_salesforce__date_spine` to reference the `stg_*` staging models instead of the source tables.
  - This was necessary since the staging models account for multiple spellings of column names while the source tables do not.

## Under the hood
- Added `--depends_on:` comments to `int_salesforce__date_spine` to prevent errors during `dbt run`.
- Added `flags.WHICH in ('run', 'build')` as a condition in `int_salesforce__date_spine` to prevent call statements from querying the staging models during a `dbt compile`.

# dbt_salesforce v1.1.0
[PR #55](https://github.com/fivetran/dbt_salesforce/pull/55) includes the following updates:

## 🚨 Breaking Change 🚨
- This change is made breaking due to changes made in the source package. See the [v1.1.0 dbt_salesforce_source release notes](https://github.com/fivetran/dbt_salesforce_source/releases/tag/v1.1.0) for more details.
- Added logic to support user-specified scenarios where the Fivetran Salesforce connector syncs column names using the original Salesforce API naming convention. For example, while Fivetran typically provides the column as `created_date`, some users might choose to receive it as `CreatedDate` according to the API naming. This update ensures the package is automatically compatible with both naming conventions.
  - Specifically, the package now performs a COALESCE, preferring the original Salesforce API naming. If the original naming is not present, the Fivetran version is used instead.
  - Renamed columns are now explicitly cast to prevent conflicts during the COALESCE. 
  - ❗This change is considered breaking since the resulting column types may differ from prior versions of this package.

## Under the hood
- Added validation test to ensure the final column names generated before and after this update remain the same.

# dbt_salesforce v1.0.2
[PR #52](https://github.com/fivetran/dbt_salesforce/pull/52) includes the following updates:

## Bug fixes
- Updated model `int_salesforce__date_spine` to accommodate when the Salesforce `lead` object exists but has no records. In this case, the model now defaults to a range of one-month from the current date.

## Under the hood
- Updated structure of model `int_salesforce__date_spine` for improved performance and maintainability.
- Updated maintainer pull request template.

# dbt_salesforce v1.0.1
[PR #48](https://github.com/fivetran/dbt_salesforce/pull/48) includes the following updates:

## Bug Fix
- Aligns the `last_date_query` logic in the `int_salesforce__date_spine` model with the `first_date_query` logic. This ensures that users with empty `opportunity` tables will have a valid end-date (based on `lead` instead of `opportunity`) for the `salesforce__daily_activity` end model.
  - Also adds coalesce-logic to `int_salesforce__date_spine` to ensure a succesful run without `lead` data.

## Documentation
- Documents how users without an `opportunity` table can still have the package run successfully for them. See [README](https://github.com/fivetran/dbt_salesforce?tab=readme-ov-file#working-without-an-opportunity-table) for details.

## Under the Hood
- Included auto-releaser GitHub Actions workflow to automate future releases.

# 🚨 Notice for Quickstart Data Model Users Only 🚨
Please note that this data model will now create a new transformation for **all** your Salesforce objects (tables) to replicate and include the relevant Salesforce formula fields. With the addition of formula fields, your transformation schema will change to <connector_schema> + `_quickstart`, rather than inheriting the schema from your connector. Please make sure you adjust downstream queries accordingly. If you wish to disable any of these new transformations you may remove them within the UI.

If you are not already a Quickstart Data Model user, you can find out more information [here](https://fivetran.com/docs/transformations/quickstart)!

# dbt_salesforce v1.0.0 

**📣 THIS IS A MAJOR PACKAGE RELEASE! 📣** More details below. 

[PR #45](https://github.com/fivetran/dbt_salesforce/pull/45) includes the following updates:

## 🚨 Breaking Change 🚨
- We have removed all `tmp` models in the dependent `dbt_salesforce_source` package, and will use the `fivetran_utils.fill_staging_column` macro to compare directly to our source models in your schemas.

## 🚀 Feature Updates 🚀 
- We have added daily history mode models in the [`models/salesforce_history`](https://github.com/fivetran/dbt_salesforce/tree/main/models/salesforce_history) folder [based off of Fivetran's history mode feature](https://fivetran.com/docs/core-concepts/sync-modes/history-mode), pulling from source models in `dbt_salesforce_source`. This will allow customers to utilize the Fivetran history mode feature, which records every version of each record in the source table from the moment this mode is activated in the equivalent tables.

- **IMPORTANT: All fields in your Salesforce history mode connector that are being synced are being included in the end models**. To change which fields are brought in via end models, you will need to update the fields you are bringing in via your history mode connector in Fivetran and then run a `dbt run --full-refresh`. [See the DECISIONLOG for more details](https://github.com/fivetran/dbt_salesforce_source/blob/main/DECISIONLOG.md).

- Below are the new models included in this update:

|**Model added**|**Description** 
-----|----- 
| [salesforce__account_daily_history](https://fivetran.github.io/dbt_salesforce/#!/model/model.salesforce.salesforce__account_daily_history) | Each record is a daily record in an account, starting with its first active date and updating up toward either the current date (if still active) or its last active date.  
| [salesforce__contact_daily_history](https://fivetran.github.io/dbt_salesforce/#!/model/model.salesforce.salesforce__contact_daily_history) |  Each record is a daily record in an contact, starting with its first active date and updating up toward either the current date (if still active) or its last active date.
| [salesforce__opportunity_daily_history](https://fivetran.github.io/dbt_salesforce/#!/model/model.salesforce.salesforce__opportunity_daily_history) | Each record is a daily record in an opportunity, starting with its first active date and updating up toward either the current date (if still active) or its last active date. 

- All history models are incremental due to the volume of data being ingested. 

- We support the option to pull from both your standard Salesforce and History Mode connectors simultaneously from their specific database/schemas.  We also support pulling from just your History Mode connector on its own and bypassing the standard connector on its own. [See more detailed instructions for configuring your history mode database and schema variables in the README](https://github.com/fivetran/dbt_salesforce/blob/main/README.md#configuring-your-salesforce-history-mode-database-and-schema-variables).

- These models are disabled by default due to their size, so you will need to set the below variable configurations for each of the individual models you want to utilize in your `dbt_project.yml`. [More details are available in the README](https://github.com/fivetran/dbt_salesforce/blob/main/README.md#enabling-salesforce-history-mode-models).

```yml 
vars:
  salesforce__[history_model]_enabled: true ##Ex: salesforce__account_history_enabled: true          
```

- We've added variable configuration that will allow you to filter the history start and end dates to filter down the data you ingest in each model. See the `Setting the date range for the Salesforce Daily History models` [section in the README](https://github.com/fivetran/dbt_salesforce/blob/main/README.md#filter-your-salesforce-history-mode-models-with-field-variable-conditionals) for more details. 

## 🔎 Under The Hood 🔎
- We have deprecated the `using_[source]_history_mode_active_records` variables. The introduction of the new history mode capabilities in this package made these variables redundant.  

# dbt_salesforce v0.9.3
## 🪲 Bug Fix ⚒️
[PR #44](https://github.com/fivetran/dbt_salesforce/pull/44) introduces the following update:

- Updated the `first_date_query` logic in `int_salesforce__date_spine` to select first date from the minimum `created_date` on the `opportunity` source when the `lead` source is not available.

# dbt_salesforce v0.9.2
## Documentation and Notice Updates
[PR #42](https://github.com/fivetran/dbt_salesforce/pull/42) includes the following update:

- Notices were added to both the top of the CHANGELOG and within the README to alert users of the Quickstart Data Model that Salesforce formulas will be replicated in the Fivetran transformation. For non Quickstart Data Model users there will be no change following this update. 
  - If you would like to learn more about the Quickstart Data Model for Salesforce you can find more information [here](https://fivetran.com/docs/transformations/quickstart). 

# dbt_salesforce v0.9.1
## Bug Fixes
[PR #40](https://github.com/fivetran/dbt_salesforce/pull/40) includes the following bug fixes.
- The `salesforce__opportunity_pass_through_columns` passthrough variable config has been removed from the `salesforce__opportunity_enhanced` to ensure duplicate columns are not introduced when leveraging the opportunity passthrough functionality.
  - When using the `salesforce__opportunity_pass_through_columns` variable, you will still see the results populated in the `salesforce__opportunity_enhanced`. The fields are already introduced via the `opportunity.*` in the select statement. 

# dbt_salesforce v0.9.0

## 🚨 Breaking Changes 🚨:
[PR #38](https://github.com/fivetran/dbt_salesforce/pull/38) includes the following breaking changes:

- Updates the old passthrough column methodology to allow for aliasing and/or transformations of any field names brought in. This is useful, for example, if you wish to bring in fields across different Salesforce objects that may have the same names and wish to alias them to avoid confusion, particularly if any of the objects are joined together.

- Additionally, in the `salesforce__opportunity_enhanced` model, the old `opportunity_enhanced_pass_through_columns` variable has been replaced with the existing variables from the staging models (see below). This is because we updated the `salesforce__opportunity_enhanced` model with regards to how custom fields passed through from the `user` table are dealt with. Since the `user` model is joined in two times, once as information about an opportunity owner and the other about an opportunity manager, to avoid ambiguity, custom fields passed through from the user table will be suffixed based on whether it belongs to a user who is an `_owner` or a `_manager`. 

- Finally, we have added the `salesforce__` prefix to all the passthrough variables:

|**Old**|**New**
-----|-----
| account_pass_through_columns | salesforce__account_pass_through_columns
| contact_pass_through_columns | salesforce__contact_pass_through_columns
| event_pass_through_columns | salesforce__event_pass_through_columns
| lead_pass_through_columns | salesforce__lead_pass_through_columns
| opportunity_pass_through_columns | salesforce__opportunity_pass_through_columns
| opportunity_line_item_pass_through_columns   | salesforce__opportunity_line_item_pass_through_columns
| order_pass_through_columns | salesforce__order_pass_through_columns
| product_2_pass_through_columns | salesforce__product_2_pass_through_columns
| task_pass_through_columns | salesforce__task_pass_through_columns
| user_role_pass_through_columns | salesforce__user_role_pass_through_columns
| user_pass_through_columns | salesforce__user_pass_through_columns

 ## Under the Hood:

- Incorporated the new `fivetran_utils.drop_schemas_automation` macro into the end of each Buildkite integration test job.
- Updated the pull request [templates](/.github).


# dbt_salesforce v0.8.0

## 🚨 Breaking Changes 🚨:
[PR #36](https://github.com/fivetran/dbt_salesforce/pull/36) includes the following breaking changes:
- Dispatch update for dbt-utils to dbt-core cross-db macros migration. Specifically `{{ dbt_utils.<macro> }}` have been updated to `{{ dbt.<macro> }}` for the below macros:
    - `any_value`
    - `bool_or`
    - `cast_bool_to_text`
    - `concat`
    - `date_trunc`
    - `dateadd`
    - `datediff`
    - `escape_single_quotes`
    - `except`
    - `hash`
    - `intersect`
    - `last_day`
    - `length`
    - `listagg`
    - `position`
    - `replace`
    - `right`
    - `safe_cast`
    - `split_part`
    - `string_literal`
    - `type_bigint`
    - `type_float`
    - `type_int`
    - `type_numeric`
    - `type_string`
    - `type_timestamp`
    - `array_append`
    - `array_concat`
    - `array_construct`
- For `current_timestamp` and `current_timestamp_in_utc` macros, the dispatch AND the macro names have been updated to the below, respectively:
    - `dbt.current_timestamp_backcompat`
    - `dbt.current_timestamp_in_utc_backcompat`
- Dependencies on `fivetran/fivetran_utils` have been upgraded, previously `[">=0.3.0", "<0.4.0"]` now `[">=0.4.0", "<0.5.0"]`.

# dbt_salesforce v0.7.2
PR [#35](https://github.com/fivetran/dbt_salesforce/pull/35) incorporates the following updates:
## Bug Fixes
  - Add all model variables to the README "Disabling Models" section
  - Remove model variables from this package's `dbt_project.yml` to avoid potential conflict with a user's settings.
  

# dbt_salesforce v0.7.1
## Features
  - Resolving bug in `salesforce__contact_enhanced` when using user passthrough columns.
  - Resolving bug in `salesforce__opportunity_line_item_enhanced` when using user passthrough columns.  

## Contributors
- [@calder-holt](https://github.com/calder-holt) ([#32](https://github.com/fivetran/dbt_salesforce/pull/32))

# dbt_salesforce v0.7.0
🎉 Salesforce Package Updates 🎉

PR [#30](https://github.com/fivetran/dbt_salesforce/pull/30) includes various updates to the Salesforce package! To improve its utility, the changes include the following:
## Features
  - Creating a new `salesforce__contact_enhanced`, `salesforce__daily_activity`, and `salesforce__opportunity_line_item_enhanced` model as well as updating the `salesforce__opportunity_enhanced` model.
  - Allowing [formula fields](https://github.com/fivetran/dbt_salesforce#adding-formula-fields-as-pass-through-columns) to be added as passthrough columns. We added integration with the Salesforce Formula package by embedding the macro outputs as part of our staging models so that your custom formula fields can be included.
  - Add [enable/disable configs](https://github.com/fivetran/dbt_salesforce#disabling-models) for tables that you may not be syncing
  - Add [identifier variables](https://github.com/fivetran/dbt_salesforce#change-the-source-table-references) in case a source table has a different name from the default
  - Add [history mode configs](https://github.com/fivetran/dbt_salesforce#salesforce-history-mode) for the new source tables
  - Add [passthrough column configs](https://github.com/fivetran/dbt_salesforce#adding-passthrough-columns) for additional columns that you wish to populate in the end models



# dbt_salesforce v0.6.0
## Features
- Updated package to align with most recent standards:
  - Updated formatting in our `sql` files.
  - The README has been updated to reflect our rehaul of our documentation style to make it more straightforward. 
([#28](https://github.com/fivetran/dbt_salesforce/pull/28))
# dbt_salesforce v0.5.1
## Features
- Support for Databricks compatibility! ([#24](https://github.com/fivetran/dbt_salesforce/pull/24))
- Added feature to disable `user_role` table if not being synced. This will build the models while ignoring metrics depending on the `user_role` table.

# dbt_salesforce v0.5.0
🎉 dbt v1.0.0 Compatibility 🎉
## 🚨 Breaking Changes 🚨
- Adjusts the `require-dbt-version` to now be within the range [">=1.0.0", "<2.0.0"]. Additionally, the package has been updated for dbt v1.0.0 compatibility. If you are using a dbt version <1.0.0, you will need to upgrade in order to leverage the latest version of the package.
  - For help upgrading your package, I recommend reviewing this GitHub repo's Release Notes on what changes have been implemented since your last upgrade.
  - For help upgrading your dbt project to dbt v1.0.0, I recommend reviewing dbt-labs [upgrading to 1.0.0 docs](https://docs.getdbt.com/docs/guides/migration-guide/upgrading-to-1-0-0) for more details on what changes must be made.
- Upgrades the package dependency to refer to the latest `dbt_salesforce_source`. Additionally, the latest `dbt_salesforce_source` package has a dependency on the latest `dbt_fivetran_utils`. Further, the latest `dbt_fivetran_utils` package also has a dependency on `dbt_utils` [">=0.8.0", "<0.9.0"].
  - Please note, if you are installing a version of `dbt_utils` in your `packages.yml` that is not in the range above then you will encounter a package dependency error.

# dbt_salesforce v0.1.0 -> v0.4.0
Refer to the relevant release notes on the Github repository for specific details for the previous releases. Thank you!
