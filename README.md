# Multi-Touch Attribution & Marketing Budget Optimisation Platform

An independent marketing analytics project built with **Supabase, PostgreSQL, SQL and Softr**. The project analyses customer journeys across marketing channels, compares attribution models and explores data-led budget allocation.

**Live dashboard:** https://attribution-hub.mysoftr.app

## Project goals

- Model customer journeys, marketing touchpoints, channel data and marketing expenditure in a relational PostgreSQL database.
- Compare First-Touch, Last-Touch, Linear and Time-Decay attribution.
- Report attributed revenue, attributed conversions and return on ad spend (ROAS).
- Explore a ROAS-weighted marketing budget allocation scenario.
- Validate that each attribution model reconciles to the source conversion totals.

## Technology

- **Database:** Supabase / PostgreSQL
- **Analysis:** SQL
- **Dashboard:** Softr

## Repository structure

```text
database/
  01_schema.sql
  02_reporting_views.sql
data/
  seed_channels.sql
  seed_journeys.sql
  seed_marketing_spend.sql
  seed_touchpoints.sql
sql/
  attribution/
    attribution_results.sql
  analysis/
    channel_roas.sql
    dashboard_kpis.sql
    attribution_model_comparison.sql
    budget_allocation_scenario.sql
  quality/
    data_quality_audit.sql
    attribution_reconciliation.sql
```

## SQL analysis

| File | Purpose |
|---|---|
| `database/02_reporting_views.sql` | Creates secure dashboard views for KPIs, attribution comparison and channel ROAS. |
| `sql/attribution/attribution_results.sql` | Attribution view with First-Touch, Last-Touch, Linear and Time-Decay models. |
| `sql/analysis/dashboard_kpis.sql` | Returns headline journey, touchpoint, revenue, spend and overall ROAS metrics. |
| `sql/analysis/attribution_model_comparison.sql` | Summarises revenue and conversion credit by attribution model. |
| `sql/analysis/channel_roas.sql` | Compares attributed revenue with channel marketing spend for each model. |
| `sql/analysis/budget_allocation_scenario.sql` | Produces an illustrative ROAS-weighted budget split. |
| `sql/quality/data_quality_audit.sql` | Checks missing relationships, invalid values and repeated source records. |
| `sql/quality/attribution_reconciliation.sql` | Checks whether each model allocates all source conversion revenue and conversion credit. |

The attribution view definition was recovered from the live Supabase database. The ROAS, budget scenario, data-quality and reconciliation scripts are portfolio analysis queries tested against the project database.

## Running the SQL

1. Review `database/01_schema.sql`. It is a reconstructed schema reference based on the live database, not the original migration history.
2. For a fresh database, create the schema before loading the seed data.
3. Load the seed files in this order: channels, journeys, marketing spend, then touchpoints.
4. Review and run `sql/attribution/attribution_results.sql` to create the attribution view.
5. Run `database/02_reporting_views.sql` to create the reporting views and apply the documented view permissions.
6. Run the analysis and quality-check queries.

The seed scripts contain the deduplicated sample dataset. Run them only against a fresh database; do not rerun them against a populated database because they insert fixed IDs and records.

## Data-quality and reconciliation results

The live sample database contains six journeys, 16 touchpoints and four channel-spend records. All six journeys have touchpoints, and the duplicate-group checks return zero.

The attribution reconciliation query was run against the live database. First-Touch, Last-Touch, Linear and Time-Decay each allocate **$4,400.00** of source conversion revenue and **6.00** conversions, with a zero revenue difference for every model.

The current sample data returns $4,400 in conversion revenue, $11,500 in recorded marketing spend and 0.38 overall ROAS. Currency units follow the sample data. This is a small demonstration dataset, not a performance benchmark.

The budget allocation query is an illustrative heuristic based on historical ROAS. It is not a causal model or a statistically optimised spend recommendation. Results should be interpreted as sample analysis, not proof of real campaign performance.

## Suggested Softr dashboard layout

Use the reporting views as read-only dashboard sources:

1. **KPI cards:** total journeys, conversion revenue, marketing spend and overall ROAS from `dashboard_kpis`.
2. **Attribution comparison:** a bar chart of attributed revenue by model from `attribution_model_comparison`.
3. **Channel performance:** a table from `channel_roas`, with model and channel filters where supported.
4. **Budget scenario:** a table from `budget_allocation_scenario.sql`; label the proposed budget as a scenario assumption.
5. **Data quality:** keep the audit and reconciliation queries as internal checks rather than headline performance charts.

The current KPI view is all-time. The current channel ROAS view compares all-time attributed revenue with spend aggregated across all recorded spend months. Do not add a date filter to only one side of a ROAS calculation; conversion revenue and spend must use compatible reporting periods. The current sample covers a very small time window, so period-based performance conclusions would be premature.

## Dashboard reporting views and access

The live Supabase database includes three read-only reporting views:

- `public.dashboard_kpis` — headline journey, touchpoint, revenue, spend and ROAS metrics.
- `public.attribution_model_comparison` — attributed revenue and conversion credit by model.
- `public.channel_roas` — attributed revenue, spend and ROAS by model and channel.

The existing `public.attribution_results` view and the three reporting views use PostgreSQL `security_invoker`, so the querying role's table permissions and row-level security apply. Direct SELECT access to these views is currently limited to the database `postgres` and `service_role` roles; it has been revoked from `anon` and `authenticated`. Confirm the exact PostgreSQL role used by the Softr connection before granting it read access. Do not expose the `service_role` key or database superuser credentials in a client-side app.

The reporting views were tested against the cleaned sample data. Database-level tests do not prove that the Softr connection is active; that must be verified in the Softr workspace after the required plan and connection are available.

## Project links

- [Open the live Softr dashboard](https://attribution-hub.mysoftr.app)
- [View the Supabase project](https://supabase.com/dashboard/project/ruuntetcosotlvschait)
- [View the GitHub repository](https://github.com/JemmyAzuka/multi-touch-attribution-marketing-optimisation)
