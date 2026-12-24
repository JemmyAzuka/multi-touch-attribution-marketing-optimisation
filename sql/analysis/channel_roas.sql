-- Channel ROAS analysis using the existing public.attribution_results view.
-- Newly developed portfolio query (not recovered from Supabase SQL history).
-- Attribution is all-time in the current view, so spend is aggregated across
-- all recorded months to keep the reporting periods aligned.
-- Review duplicate spend rows before interpreting ROAS as a business result.

WITH spend_by_channel AS (
    SELECT channel_id, SUM(amount) AS total_spend
    FROM public.marketing_spend
    GROUP BY channel_id
),
attribution_by_channel AS (
    SELECT
        model,
        channel_id,
        channel_name,
        SUM(attributed_revenue) AS attributed_revenue,
        SUM(attributed_conversions) AS attributed_conversions
    FROM public.attribution_results
    GROUP BY model, channel_id, channel_name
)
SELECT
    a.model,
    a.channel_id,
    a.channel_name,
    ROUND(a.attributed_revenue, 2) AS attributed_revenue,
    ROUND(COALESCE(s.total_spend, 0), 2) AS total_marketing_spend,
    ROUND(a.attributed_revenue / NULLIF(s.total_spend, 0), 2) AS roas,
    ROUND(a.attributed_conversions, 2) AS attributed_conversions
FROM attribution_by_channel a
LEFT JOIN spend_by_channel s USING (channel_id)
ORDER BY a.model, roas DESC NULLS LAST, a.channel_name;
