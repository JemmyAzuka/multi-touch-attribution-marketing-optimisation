-- Reporting views for the Softr marketing analytics dashboard.
-- Views use invoker permissions so underlying table grants and RLS apply.
-- Access is limited to postgres/service_role until the Softr connection role
-- has been confirmed. Do not grant anon/authenticated access by default.

ALTER VIEW public.attribution_results SET (security_invoker = true);

CREATE OR REPLACE VIEW public.dashboard_kpis
WITH (security_invoker = true)
AS
SELECT
  COUNT(DISTINCT j.id) AS total_journeys,
  COUNT(DISTINCT j.id) FILTER (WHERE j.conversion_value > 0) AS converted_journeys,
  (SELECT COUNT(*) FROM public.touchpoints) AS total_touchpoints,
  COALESCE(SUM(j.conversion_value), 0)::numeric(14,2) AS total_conversion_revenue,
  COALESCE((SELECT SUM(ms.amount) FROM public.marketing_spend ms), 0)::numeric(14,2) AS total_marketing_spend,
  ROUND(
    COALESCE(SUM(j.conversion_value), 0)
    / NULLIF((SELECT SUM(ms.amount) FROM public.marketing_spend ms), 0),
    2
  ) AS overall_roas,
  ROUND(AVG(j.conversion_value), 2) AS average_conversion_value
FROM public.journeys j;

CREATE OR REPLACE VIEW public.attribution_model_comparison
WITH (security_invoker = true)
AS
SELECT
  ar.model,
  ROUND(SUM(ar.attributed_revenue), 2) AS attributed_revenue,
  ROUND(SUM(ar.attributed_conversions), 2) AS attributed_conversions,
  COUNT(*) FILTER (
    WHERE ar.attributed_revenue > 0 OR ar.attributed_conversions > 0
  ) AS channels_receiving_credit
FROM public.attribution_results ar
GROUP BY ar.model;

CREATE OR REPLACE VIEW public.channel_roas
WITH (security_invoker = true)
AS
WITH spend AS (
  SELECT ms.channel_id, SUM(ms.amount)::numeric AS total_spend
  FROM public.marketing_spend ms
  GROUP BY ms.channel_id
)
SELECT
  ar.model,
  ar.channel_id,
  ar.channel_name,
  ROUND(SUM(ar.attributed_revenue), 2) AS attributed_revenue,
  ROUND(SUM(ar.attributed_conversions), 2) AS attributed_conversions,
  COALESCE(sp.total_spend, 0)::numeric(14,2) AS total_spend,
  ROUND(SUM(ar.attributed_revenue) / NULLIF(sp.total_spend, 0), 2) AS roas
FROM public.attribution_results ar
LEFT JOIN spend sp ON sp.channel_id = ar.channel_id
GROUP BY ar.model, ar.channel_id, ar.channel_name, sp.total_spend;

REVOKE ALL ON TABLE
  public.attribution_results,
  public.dashboard_kpis,
  public.attribution_model_comparison,
  public.channel_roas
FROM PUBLIC, anon, authenticated;

GRANT SELECT ON TABLE
  public.attribution_results,
  public.dashboard_kpis,
  public.attribution_model_comparison,
  public.channel_roas
TO postgres, service_role;
