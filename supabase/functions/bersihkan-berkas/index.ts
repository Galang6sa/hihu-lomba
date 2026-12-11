// Edge Function "bersihkan-berkas": menghapus berkas Storage milik berkas lomba
// yang sudah dihapus (termasuk yang ikut terhapus bersama lombanya), dari
// antrean public.storage_cleanup. Dipanggil berkala oleh workflow GitHub
// "Jaga backend", yang sekaligus menjaga project Supabase gratis tetap aktif.
//
// Keamanan: hanya menerima header x-hihu-cron yang sama dengan secret
// CRON_SECRET (diisi di Supabase > Edge Functions > Secrets dan di GitHub).
import { createClient } from "npm:@supabase/supabase-js@2";

const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";
const CRON_SECRET = Deno.env.get("CRON_SECRET") ?? "";
const BUCKET = "card-files";

function namedKey(jsonVar: string, legacyVar: string): string {
  try {
    const parsed = JSON.parse(Deno.env.get(jsonVar) ?? "{}") as Record<string, string>;
    if (parsed["default"]) return parsed["default"];
  } catch {
    // Abaikan: pakai kunci lama.
  }
  return Deno.env.get(legacyVar) ?? "";
}

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });
}

Deno.serve(async (req) => {
  if (!CRON_SECRET) return json({ error: "CRON_SECRET belum diisi" }, 503);
  if (req.headers.get("x-hihu-cron") !== CRON_SECRET) return json({ error: "Tidak diizinkan" }, 401);

  const admin = createClient(SUPABASE_URL, namedKey("SUPABASE_SECRET_KEYS", "SUPABASE_SERVICE_ROLE_KEY"));
  const { data, error } = await admin.from("storage_cleanup").select("path").order("created_at").limit(500);
  if (error) return json({ error: error.message }, 500);

  const paths = (data ?? []).map((r) => r.path as string);
  let removed = 0;
  for (let i = 0; i < paths.length; i += 100) {
    const chunk = paths.slice(i, i + 100);
    const { error: removeError } = await admin.storage.from(BUCKET).remove(chunk);
    if (removeError) return json({ removed, error: removeError.message }, 500);
    await admin.from("storage_cleanup").delete().in("path", chunk);
    removed += chunk.length;
  }
  return json({ removed, waiting: Math.max(0, paths.length - removed) });
});
