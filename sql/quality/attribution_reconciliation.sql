-- Reconcile attributed revenue and conversion credit to source journeys.
-- Every attribution model should distribute the full conversion value and
-- conversion count across channels. This is a read-only validation query.
-- A zero difference and PASS status indicate that the model reconciles.

WITH expected AS (
    SELECT
        COUNT(*) FILTER (WHERE conversion_value > 0)::numeric AS expected_conversions,
        COALESCE(SUM(conversion_value), 0)::numeric AS expected_revenue
    FROM public.journeys
),
actual AS (
    SELECT
        model,
        COALESCE(SUM(attributed_conversions), 0)::numeric AS attributed_conversions,
        COALESCE(SUM(attributed_revenue), 0)::numeric AS attributed_revenue
    FROM public.attribution_results
    GROUP BY model
)
SELECT
    a.model,
    e.expected_conversions,
    ROUND(a.attributed_conversions, 2) AS attributed_conversions,
    e.expected_revenue::numeric(14, 2) AS expected_revenue,
    ROUND(a.attributed_revenue, 2) AS attributed_revenue,
    ROUND(a.attributed_revenue - e.expected_revenue, 2) AS revenue_difference,
    CASE
        WHEN ROUND(a.attributed_revenue - e.expected_revenue, 2) = 0
         AND ROUND(a.attributed_conversions - e.expected_conversions, 2) = 0
        THEN 'PASS'
        ELSE 'CHECK'
    END AS reconciliation_status
FROM actual a
CROSS JOIN expected e
ORDER BY a.model;
