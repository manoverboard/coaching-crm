# ABCD CRM — Setup Guide

Follow these steps in order. Each section that says **Manual step** requires action in a web dashboard.

---

## Step 0 — Back up your existing data (do this first)

1. Open `scripts/export-backup.html` in **the same browser** where you currently use `crm.html`
2. Click **Download Backup JSON**
3. Keep that file somewhere safe — it's your historical record

---

## Step 1 — Create a Supabase project

**Manual step — Supabase dashboard**

1. Go to [supabase.com](https://supabase.com) and sign in (or create a free account)
2. Click **New project**
3. Choose a name (e.g. `abcd-crm`), set a strong database password, pick a region close to you
4. Wait ~2 minutes for the project to provision

---

## Step 2 — Run the database schema

**Manual step — Supabase SQL Editor**

1. In your new project, click **SQL Editor** in the left sidebar
2. Click **New query**
3. Open `supabase/schema.sql` from this repo and paste the entire contents
4. Click **Run**
5. You should see "Success. No rows returned"

**Verify RLS is on:**
Run this query to confirm:
```sql
SELECT tablename, rowsecurity
FROM pg_tables
WHERE schemaname = 'public';
```
Both `clients` and `settings` should show `rowsecurity = true`.

---

## Step 3 — Copy your Supabase credentials

**Manual step — Supabase dashboard**

1. Go to **Settings → API** in your project
2. Copy two values:
   - **Project URL** — looks like `https://abcdefgh.supabase.co`
   - **anon public** key — the long JWT string under "Project API keys"

> These are safe to use in the browser. The anon key has no power without a valid session, and Row Level Security ensures each user can only access their own data.

---

## Step 4 — Configure email auth

**Manual step — Supabase dashboard**

Since this is a personal tool, you may want to skip email confirmation so you can log in immediately:

1. Go to **Authentication → Providers → Email**
2. Toggle **Confirm email** OFF (optional but convenient for personal use)
3. Click **Save**

---

## Step 5 — Create your account

1. Deploy to Vercel first (Step 6), then visit your live URL
2. Click **"Create one"** on the login screen
3. Enter your email and a strong password
4. Sign in

**Or** create your account directly in Supabase:
1. Go to **Authentication → Users → Add user**
2. Enter your email and password
3. Click **Create user**

---

## Step 6 — Deploy to Vercel

**Manual step — Vercel dashboard**

### 6a. Push this repo to GitHub

```bash
git add .
git commit -m "Initial Supabase CRM"
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO.git
git push -u origin main
```

### 6b. Import on Vercel

1. Go to [vercel.com](https://vercel.com) and sign in
2. Click **Add New → Project**
3. Import your GitHub repo
4. Under **Environment Variables**, add:

   | Name                  | Value                          |
   |-----------------------|--------------------------------|
   | `SUPABASE_URL`        | your Project URL from Step 3   |
   | `SUPABASE_ANON_KEY`   | your anon public key from Step 3 |

5. Leave Framework Preset as **Other** (this is a plain HTML + Vercel Functions project)
6. Click **Deploy**

Vercel will give you a URL like `https://your-project.vercel.app`.

---

## Step 7 — Import your old data

Once you're logged in on the live site:

1. Click **Import CSV** in the footer
2. Use a CSV exported from your old `crm.html` (use its **Export CSV** button first), **or**
3. If you have no CSV, your data is already gone — but you have the JSON backup from Step 0 as a reference

> The JSON backup from Step 0 is a raw record. If you need to import it, convert it to CSV format matching the CRM's column order, or enter clients manually.

---

## Step 8 — Local development (optional)

To run the app locally:

```bash
# Install Vercel CLI
npm i -g vercel

# Copy the env template
cp .env.local.example .env.local
# Fill in SUPABASE_URL and SUPABASE_ANON_KEY in .env.local

# Run locally (serves /public and /api together)
vercel dev
```

The app will be at `http://localhost:3000`.

---

## Security summary

| Layer | What it does |
|---|---|
| Supabase Auth | No data is accessible without a valid session |
| Row Level Security | Every DB query is scoped to `auth.uid() = user_id` — even if someone got your anon key, they can't read other users' data |
| `/api/config` endpoint | Credentials never live in static HTML or the git repo |
| `.env.local` / Vercel env vars | Credentials rotate without touching source code |
| `.gitignore` | `.env.local` is excluded from version control |

---

## File structure

```
├── api/
│   └── config.js              ← Vercel serverless: returns env vars to browser
├── public/
│   └── index.html             ← The full CRM app (Supabase-backed)
├── scripts/
│   └── export-backup.html     ← One-time tool: export your old localStorage data
├── supabase/
│   └── schema.sql             ← Run once in Supabase SQL Editor
├── .env.local.example         ← Copy to .env.local for local dev
├── .gitignore
├── package.json
└── vercel.json
```
