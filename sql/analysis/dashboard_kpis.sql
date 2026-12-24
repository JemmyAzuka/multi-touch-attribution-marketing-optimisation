-- Dashboard KPI summary for the current sample dataset.
-- All-time figures; align date filters across revenue and spend before
-- using this pattern for a production reporting period.
WITH journey_metrics AS (
    SELECT
        COUNT(*)::INTEGER AS total_journeys,
        COUNT(*) FILTER (WHERE conversion_value > 0)::INTEGER AS converted_journeys,
        COALESCE(SUM(conversion_value), 0) AS total_conversion_revenue
    FROM public.journeys
),
touchpoint_metrics AS (
    SELECT COUNT(*)::INTEGER AS total_touchpoints
    FROM public.touchpoints
),
spend_metrics AS (
    SELECT COALESCE(SUM(amount), 0) AS total_marketing_spend
    FROM public.marketing_spend
)
SELECT
    j.total_journeys,
    j.converted_journeys,
    t.total_touchpoints,
    ROUND(j.total_conversion_revenue, 2) AS total_conversion_revenue,
    ROUND(s.total_marketing_spend, 2) AS total_marketing_spend,
    ROUND(
        j.total_conversion_revenue / NULLIF(s.total_marketing_spend, 0),
        2
    ) AS overall_roas,
    ROUND(
        j.total_conversion_revenue / NULLIF(j.converted_journeys, 0),
        2
    ) AS average_conversion_value
FROM journey_metrics j
CROSS JOIN touchpoint_metrics t
CROSS JOIN spend_metrics s;
