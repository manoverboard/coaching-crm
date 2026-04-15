-- ============================================================
-- ABCD CRM — Supabase Schema
-- Run this entire file in the Supabase SQL Editor once.
-- ============================================================

-- ── clients ──────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.clients (
    id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id       UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,

    first_name    TEXT        NOT NULL DEFAULT '',
    last_name     TEXT        NOT NULL DEFAULT '',
    email         TEXT        NOT NULL DEFAULT '',
    phone         TEXT        NOT NULL DEFAULT '',
    location      TEXT        NOT NULL DEFAULT '',
    intro         TEXT        NOT NULL DEFAULT '',
    referral      TEXT        NOT NULL DEFAULT '',
    active        BOOLEAN     NOT NULL DEFAULT TRUE,

    session_date_1  DATE,
    duration_1      NUMERIC(5,1),
    session_date_2  DATE,
    duration_2      NUMERIC(5,1),
    session_date_3  DATE,
    duration_3      NUMERIC(5,1),
    session_date_4  DATE,
    duration_4      NUMERIC(5,1),
    session_date_5  DATE,
    duration_5      NUMERIC(5,1),

    notes         TEXT        NOT NULL DEFAULT '',
    created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index for the most common query pattern (load all clients for a user)
CREATE INDEX IF NOT EXISTS clients_user_id_created_at_idx
    ON public.clients (user_id, created_at DESC);

-- ── settings ─────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.settings (
    id          UUID    PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     UUID    NOT NULL UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
    page_title  TEXT    NOT NULL DEFAULT 'Client CRM'
);

-- ── Row Level Security ────────────────────────────────────────
-- Each authenticated user can only read/write their own rows.
-- The anon key cannot access any data at all.

ALTER TABLE public.clients  ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.settings ENABLE ROW LEVEL SECURITY;

-- clients: full access for the owning user only
DROP POLICY IF EXISTS "clients_owner_all" ON public.clients;
CREATE POLICY "clients_owner_all" ON public.clients
    FOR ALL
    TO authenticated
    USING     (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- settings: full access for the owning user only
DROP POLICY IF EXISTS "settings_owner_all" ON public.settings;
CREATE POLICY "settings_owner_all" ON public.settings
    FOR ALL
    TO authenticated
    USING     (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- ── Confirm ───────────────────────────────────────────────────
-- After running, verify with:
--   SELECT tablename, rowsecurity FROM pg_tables
--   WHERE schemaname = 'public';
-- Both tables should show rowsecurity = true.
