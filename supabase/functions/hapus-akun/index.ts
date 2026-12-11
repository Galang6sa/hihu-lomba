// Edge Function "hapus-akun": menghapus akun pengguna yang memanggilnya.
//
// 1. RPC delete_my_account (sebagai pengguna itu sendiri): keluar dari semua
//    tim, akses lomba dicabut, nama diganti "Pengguna terhapus". Data tim tetap.
// 2. Akun login dihapus lunak (soft delete) supaya catatan dan tugas lama tetap
//    tertaut ke profil yang sudah dianonimkan.
import { createClient } from "npm:@supabase/supabase-js@2";

const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";

function namedKey(jsonVar: string, legacyVar: string): string {
  try {
    const parsed = JSON.parse(Deno.env.get(jsonVar) ?? "{}") as Record<string, string>;
    if (parsed["default"]) return parsed["default"];
  } catch {
    // Abaikan: pakai kunci lama.
  }
  return Deno.env.get(legacyVar) ?? "";
}

const ANON_KEY = namedKey("SUPABASE_PUBLISHABLE_KEYS", "SUPABASE_ANON_KEY");
const SERVICE_KEY = namedKey("SUPABASE_SECRET_KEYS", "SUPABASE_SERVICE_ROLE_KEY");

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ error: "Gunakan POST" }, 405);
  const authHeader = req.headers.get("Authorization") ?? "";
  const asUser = createClient(SUPABASE_URL, ANON_KEY, { global: { headers: { Authorization: authHeader } } });
  const admin = createClient(SUPABASE_URL, SERVICE_KEY);
  const { data: auth, error: authError } = await asUser.auth.getUser();
  const me = auth?.user;
  if (authError || !me) return json({ error: "Belum login" }, 401);

  const { error: rpcError } = await asUser.rpc("delete_my_account");
  if (rpcError) return json({ error: rpcError.message }, 400);

  const { error: deleteError } = await admin.auth.admin.deleteUser(me.id, true);
  if (deleteError) return json({ error: `Akun login gagal dihapus: ${deleteError.message}` }, 500);
  return json({ ok: true });
});
