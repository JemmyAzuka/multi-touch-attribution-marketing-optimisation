-- Attribution models retrieved from the live Supabase view:
-- public.attribution_results
-- Extracted on 2026-12-24. This file documents the existing view definition.
-- It is not a migration and is not intended to be run against the live DB
-- without reviewing dependencies and permissions first.

CREATE OR REPLACE VIEW public.attribution_results AS
WITH ranked AS (
    SELECT
        j.id AS journey_id,
        j.conversion_value,
        t.channel_id,
        c.channel_name,
        t.touched_at,
        j.converted_at,
        ROW_NUMBER() OVER (
            PARTITION BY j.id
            ORDER BY t.touched_at, t.id
        ) AS first_rank,
        ROW_NUMBER() OVER (
            PARTITION BY j.id
            ORDER BY t.touched_at DESC, t.id DESC
        ) AS last_rank,
        COUNT(*) OVER (PARTITION BY j.id) AS touch_count,
        POWER(
            0.5,
            EXTRACT(EPOCH FROM j.converted_at - t.touched_at) / 604800.0
        ) AS decay_weight
    FROM public.journeys j
    JOIN public.touchpoints t ON t.journey_id = j.id
    JOIN public.channels c ON c.id = t.channel_id
    WHERE t.touched_at <= j.converted_at
),
weighted AS (
    SELECT
        ranked.*,
        SUM(ranked.decay_weight) OVER (
            PARTITION BY ranked.journey_id
        ) AS total_decay_weight
    FROM ranked
),
models AS (
    SELECT
        weighted.journey_id,
        weighted.conversion_value,
        weighted.channel_id,
        weighted.channel_name,
        'First-Touch'::TEXT AS model,
        CASE WHEN weighted.first_rank = 1 THEN 1.0 ELSE 0.0 END AS credit
    FROM weighted

    UNION ALL

    SELECT
        weighted.journey_id,
        weighted.conversion_value,
        weighted.channel_id,
        weighted.channel_name,
        'Last-Touch'::TEXT AS model,
        CASE WHEN weighted.last_rank = 1 THEN 1.0 ELSE 0.0 END AS credit
    FROM weighted

    UNION ALL

    SELECT
        weighted.journey_id,
        weighted.conversion_value,
        weighted.channel_id,
        weighted.channel_name,
        'Linear'::TEXT AS model,
        1.0 / weighted.touch_count::NUMERIC AS credit
    FROM weighted

    UNION ALL

    SELECT
        weighted.journey_id,
        weighted.conversion_value,
        weighted.channel_id,
        weighted.channel_name,
        'Time-Decay'::TEXT AS model,
        weighted.decay_weight
            / NULLIF(weighted.total_decay_weight, 0::NUMERIC) AS credit
    FROM weighted
)
SELECT
    model,
    channel_id,
    channel_name,
    COUNT(DISTINCT journey_id) FILTER (WHERE credit > 0::NUMERIC)
        AS assisted_conversions,
    SUM(credit) AS attributed_conversions,
    SUM(conversion_value * credit) AS attributed_revenue
FROM models
GROUP BY model, channel_id, channel_name;
