-- Illustrative budget allocation scenario based on channel ROAS.
-- Newly developed portfolio query; not recovered from Supabase SQL history.
-- This is a simple ROAS-weighted heuristic, NOT a causal or optimised budget
-- recommendation. It assumes historical ROAS remains stable as spend changes.
-- Edit selected_model and proposed_total_budget before running.
-- Source spend is duplicated in the current sample data; validate it first.

WITH parameters AS (
    SELECT
        'Linear'::TEXT AS selected_model,
        34500.00::NUMERIC AS proposed_total_budget
),
spend_by_channel AS (
    SELECT channel_id, SUM(amount) AS historical_spend
    FROM public.marketing_spend
    GROUP BY channel_id
),
revenue_by_channel AS (
    SELECT
        ar.channel_id,
        ar.channel_name,
        SUM(ar.attributed_revenue) AS attributed_revenue
    FROM public.attribution_results ar
    CROSS JOIN parameters p
    WHERE ar.model = p.selected_model
    GROUP BY ar.channel_id, ar.channel_name
),
channel_performance AS (
    SELECT
        r.channel_id,
        r.channel_name,
        r.attributed_revenue,
        COALESCE(s.historical_spend, 0) AS historical_spend,
        r.attributed_revenue / NULLIF(s.historical_spend, 0) AS roas
    FROM revenue_by_channel r
    LEFT JOIN spend_by_channel s USING (channel_id)
),
allocation_weights AS (
    SELECT
        *,
        CASE
            WHEN roas > 0 THEN roas / NULLIF(
                SUM(CASE WHEN roas > 0 THEN roas ELSE 0 END) OVER (),
                0
            )
            ELSE 0
        END AS allocation_weight
    FROM channel_performance
)
SELECT
    a.channel_id,
    a.channel_name,
    ROUND(a.attributed_revenue, 2) AS attributed_revenue,
    ROUND(a.historical_spend, 2) AS historical_spend,
    ROUND(a.roas, 2) AS historical_roas,
    ROUND(a.allocation_weight * p.proposed_total_budget, 2) AS proposed_budget,
    ROUND(a.allocation_weight * 100, 2) AS proposed_budget_share_pct
FROM allocation_weights a
CROSS JOIN parameters p
ORDER BY proposed_budget DESC, a.channel_name;
