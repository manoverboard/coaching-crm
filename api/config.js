/**
 * GET /api/config
 *
 * Returns the public Supabase credentials to the browser.
 * These are the anon key + project URL — safe to expose client-side
 * because Supabase Row Level Security enforces data isolation.
 *
 * Storing them server-side (rather than hardcoding in the HTML) means
 * you can rotate credentials without touching the source code.
 */
export default function handler(req, res) {
    const supabaseUrl     = process.env.SUPABASE_URL;
    const supabaseAnonKey = process.env.SUPABASE_ANON_KEY;

    if (!supabaseUrl || !supabaseAnonKey) {
        console.error('Missing SUPABASE_URL or SUPABASE_ANON_KEY environment variables');
        return res.status(500).json({ error: 'Server misconfiguration — contact the administrator.' });
    }

    // Cache for 1 hour; credentials don't change at runtime
    res.setHeader('Cache-Control', 's-maxage=3600, stale-while-revalidate');
    res.status(200).json({ supabaseUrl, supabaseAnonKey });
}
