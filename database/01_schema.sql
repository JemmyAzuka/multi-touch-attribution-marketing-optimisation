-- Multi-Touch Attribution & Marketing Budget Optimisation Platform
-- Reconstructed from the live Supabase public schema on 2026-12-24.
-- This is a schema reference/setup script; it does not insert sample rows.
-- SERIAL reproduces the integer + nextval(sequence) ID pattern observed
-- in the live database.

CREATE TABLE IF NOT EXISTS public.channels (
    id SERIAL PRIMARY KEY,
    channel_name TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS public.journeys (
    id SERIAL PRIMARY KEY,
    customer_id TEXT NOT NULL,
    converted_at TIMESTAMPTZ NOT NULL,
    conversion_value NUMERIC(12, 2) NOT NULL
);

CREATE TABLE IF NOT EXISTS public.touchpoints (
    id SERIAL PRIMARY KEY,
    journey_id INTEGER REFERENCES public.journeys(id),
    channel_id INTEGER REFERENCES public.channels(id),
    touched_at TIMESTAMPTZ NOT NULL
);

CREATE TABLE IF NOT EXISTS public.marketing_spend (
    id SERIAL PRIMARY KEY,
    channel_id INTEGER REFERENCES public.channels(id),
    spend_month DATE NOT NULL,
    amount NUMERIC(12, 2) NOT NULL
);

-- Row Level Security was enabled on all four tables in the live project.
-- No policies were found for these tables at the time of inspection.
-- RLS is enabled here to mirror that state. Do not add public policies
-- until the intended Softr/user access model has been confirmed.

ALTER TABLE public.channels ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.journeys ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.touchpoints ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.marketing_spend ENABLE ROW LEVEL SECURITY;
