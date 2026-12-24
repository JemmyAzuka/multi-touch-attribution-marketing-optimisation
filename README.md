# Multi-Touch Attribution & Marketing Budget Optimisation Platform

An independent marketing analytics project built with **Supabase, PostgreSQL, SQL and Softr**. The project analyses customer journeys across marketing channels, compares attribution models and explores data-led budget allocation.

**Live dashboard:** https://attribution-hub.mysoftr.app

## Project goals

- Model customer journeys, marketing touchpoints, channel data and marketing expenditure in a relational PostgreSQL database.
- Compare First-Touch, Last-Touch, Linear and Time-Decay attribution.
- Report attributed revenue, attributed conversions and return on ad spend (ROAS).
- Explore a ROAS-weighted marketing budget allocation scenario.

## Technology

- **Database:** Supabase / PostgreSQL
- **Analysis:** SQL
- **Dashboard:** Softr

## Repository structure

```text
database/
  01_schema.sql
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
    budget_allocation_scenario.sql
  quality/
    data_quality_audit.sql
```

## SQL analysis

| File | Purpose |
|---|---|
| `sql/attribution/attribution_results.sql` | Attribution view with First-Touch, Last-Touch, Linear and Time-Decay models. |
| `sql/analysis/channel_roas.sql` | Compares attributed revenue with channel marketing spend for each model. |
| `sql/analysis/budget_allocation_scenario.sql` | Produces an illustrative ROAS-weighted budget split. |
| `sql/quality/data_quality_audit.sql` | Checks missing touchpoints and repeated source records. |

The attribution view definition was recovered from the live Supabase database. The ROAS, budget scenario and data-quality scripts are **new analysis queries** added for this portfolio repository; they were tested as read-only queries against the project database.

## Running the SQL

1. Review `database/01_schema.sql`. It is a reconstructed schema reference based on the live database, not the original migration history.
2. For a fresh database, create the schema before loading the seed data.
3. Load the seed files in this order: channels, journeys, marketing spend, then touchpoints.
4. Review and run `sql/attribution/attribution_results.sql` to create the attribution view.
5. Run the analysis and quality-check queries.

Do not run the schema or seed scripts against the existing live project without first checking the current database and avoiding duplicate inserts.

## Data-quality note

The current sample database contains repeated touchpoint and marketing-spend records, and some journeys have no touchpoints. These issues affect attribution and ROAS results. The audit query is included so the data can be checked before interpreting the figures as business performance.

The budget allocation query is an illustrative heuristic based on historical ROAS. It is not a causal model or a statistically optimised spend recommendation.

## Project links

- [Open the live Softr dashboard](https://attribution-hub.mysoftr.app)
- [View the Supabase project](https://supabase.com/dashboard/project/ruuntetcosotlvschait)
