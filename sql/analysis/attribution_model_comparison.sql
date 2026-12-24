-- Attribution model comparison for a dashboard chart.
-- Each model allocates the same conversion revenue across channels.
SELECT
    model,
    ROUND(SUM(attributed_revenue), 2) AS attributed_revenue,
    ROUND(SUM(attributed_conversions), 2) AS attributed_conversions,
    COUNT(DISTINCT channel_id) FILTER (
        WHERE attributed_revenue > 0
    ) AS channels_receiving_credit
FROM public.attribution_results
GROUP BY model
ORDER BY CASE model
    WHEN 'First-Touch' THEN 1
    WHEN 'Last-Touch' THEN 2
    WHEN 'Linear' THEN 3
    WHEN 'Time-Decay' THEN 4
    ELSE 5
END;
