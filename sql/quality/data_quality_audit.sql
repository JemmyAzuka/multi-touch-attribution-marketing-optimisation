-- Read-only data-quality checks for the attribution project.
-- Newly developed portfolio query; this script does not modify source data.

SELECT 'journey_rows' AS metric, COUNT(*)::NUMERIC AS metric_value
FROM public.journeys

UNION ALL
SELECT 'journeys_with_touchpoints', COUNT(DISTINCT journey_id)::NUMERIC
FROM public.touchpoints

UNION ALL
SELECT 'journeys_without_touchpoints', COUNT(*)::NUMERIC
FROM public.journeys j
WHERE NOT EXISTS (
    SELECT 1 FROM public.touchpoints t WHERE t.journey_id = j.id
)

UNION ALL
SELECT 'duplicate_touchpoint_groups', COUNT(*)::NUMERIC
FROM (
    SELECT journey_id, channel_id, touched_at
    FROM public.touchpoints
    GROUP BY journey_id, channel_id, touched_at
    HAVING COUNT(*) > 1
) duplicates

UNION ALL
SELECT 'marketing_spend_rows', COUNT(*)::NUMERIC
FROM public.marketing_spend

UNION ALL
SELECT 'total_marketing_spend', COALESCE(SUM(amount), 0)::NUMERIC
FROM public.marketing_spend

UNION ALL
SELECT 'duplicate_spend_groups', COUNT(*)::NUMERIC
FROM (
    SELECT channel_id, spend_month, amount
    FROM public.marketing_spend
    GROUP BY channel_id, spend_month, amount
    HAVING COUNT(*) > 1
) duplicates;
