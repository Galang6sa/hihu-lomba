// Edge Function "kirim-notifikasi": mengirim push FCM untuk kejadian yang
// dilaporkan app setelah perubahannya sampai di server.
//
// Kejadian:
//   { type: "ditugaskan", task_id }  -> penanggung jawab tugas
//   { type: "review",     task_id }  -> pembimbing lomba itu
//   { type: "masukan",    note_id }  -> penanggung jawab tugas dan peminta review
//   { type: "catatan",    note_id }  -> orang yang disebut (@nama); untuk keputusan:
//                                       semua anggota aktif tim + tamu/pembimbing lomba
//   { type: "tes" }                  -> pemanggil sendiri (tombol "Kirim push tes" di
//                                       layar Cek notifikasi), supaya bisa dicoba dengan satu HP
//
// Keamanan: data dibaca lewat klien pengguna (RLS berlaku) dan pemanggil harus
// orang yang membuat perubahan itu. Token perangkat dibaca dengan service role.
// Pemeriksaan JWT bawaan gateway dimatikan (verify_jwt = false di config.toml)
// karena tidak cocok dengan kunci JWT asimetris; login diperiksa di sini lewat
// auth.getUser().
//
// Secret yang dibutuhkan (Supabase > Edge Functions > Secrets):
//   FCM_SERVICE_ACCOUNT = isi JSON service account Firebase
//                         (Firebase console > Project settings > Service accounts > Generate new private key)
// Tanpa secret itu, function menjawab sent: 0 dan tidak mengirim apa pun.

import { createClient } from "npm:@supabase/supabase-js@2";
import { importPKCS8, SignJWT } from "npm:jose@5";

type ServiceAccount = { project_id: string; client_email: string; private_key: string };
// jenis = id kanal notifikasi di app (tugas, review, sebutan); taskId/noteId
// dipakai app untuk membuka tugas atau catatan yang dimaksud.
type Message = { users: string[]; title: string; body: string; cardId: string; jenis: string; taskId?: string; noteId?: string };

const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";

// Kunci baru (publishable/secret, JSON bernama) diutamakan; kunci lama
// (anon/service_role) dipakai jika project belum memakai kunci baru.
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

function serviceAccount(): ServiceAccount | null {
  const raw = Deno.env.get("FCM_SERVICE_ACCOUNT");
  if (!raw) return null;
  try {
    return JSON.parse(raw) as ServiceAccount;
  } catch {
    return null;
  }
}

async function googleAccessToken(sa: ServiceAccount): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  const key = await importPKCS8(sa.private_key, "RS256");
  const assertion = await new SignJWT({ scope: "https://www.googleapis.com/auth/firebase.messaging" })
    .setProtectedHeader({ alg: "RS256", typ: "JWT" })
    .setIssuer(sa.client_email)
    .setSubject(sa.client_email)
    .setAudience("https://oauth2.googleapis.com/token")
    .setIssuedAt(now)
    .setExpirationTime(now + 3600)
    .sign(key);
  const res = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({ grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer", assertion }),
  });
  const data = await res.json();
  if (!data.access_token) throw new Error(`Token Google gagal: ${JSON.stringify(data)}`);
  return data.access_token as string;
}

function unique(ids: (string | null | undefined)[], except: string): string[] {
  return [...new Set(ids.filter((id): id is string => !!id && id !== except))];
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ error: "Gunakan POST" }, 405);
  const sa = serviceAccount();
  if (!sa) return json({ sent: 0, reason: "FCM_SERVICE_ACCOUNT belum diisi" });

  const authHeader = req.headers.get("Authorization") ?? "";
  const asUser = createClient(SUPABASE_URL, ANON_KEY, { global: { headers: { Authorization: authHeader } } });
  const admin = createClient(SUPABASE_URL, SERVICE_KEY);
  const { data: auth, error: authError } = await asUser.auth.getUser();
  const me = auth?.user;
  if (authError || !me) return json({ error: "Belum login" }, 401);

  let events: Array<Record<string, string>> = [];
  try {
    const body = await req.json();
    events = Array.isArray(body?.events) ? body.events.slice(0, 20) : [];
  } catch {
    return json({ error: "Isi permintaan tidak valid" }, 400);
  }

  const messages: Message[] = [];
  let wantsTest = false;
  for (const ev of events) {
    if (ev.type === "tes") {
      wantsTest = true;
      messages.push({ users: [me.id], title: "Push dari server sampai", body: "Notifikasi tim (ditugaskan, disebut, review) akan muncul seperti ini.", cardId: "", jenis: "tugas" });
    } else if ((ev.type === "ditugaskan" || ev.type === "review") && ev.task_id) {
      const { data: task } = await asUser
        .from("tasks")
        .select("id, title, card_id, assignee_id, updated_by, review_requested_by, cards(title)")
        .eq("id", ev.task_id)
        .maybeSingle();
      if (!task) continue;
      // deno-lint-ignore no-explicit-any
      const lomba = (task as any).cards?.title ?? "lomba";
      if (ev.type === "ditugaskan" && task.updated_by === me.id && task.assignee_id && task.assignee_id !== me.id) {
        messages.push({ users: [task.assignee_id], title: "Tugas baru untukmu", body: `${task.title} · ${lomba}`, cardId: task.card_id, jenis: "tugas", taskId: task.id });
      }
      if (ev.type === "review" && task.review_requested_by === me.id) {
        const { data: advisors } = await admin
          .from("card_access")
          .select("user_id")
          .eq("card_id", task.card_id)
          .eq("role", "pembimbing");
        const ids = unique((advisors ?? []).map((a) => a.user_id as string), me.id);
        if (ids.length) {
          messages.push({ users: ids, title: "Permintaan review", body: `${task.title} · ${lomba}`, cardId: task.card_id, jenis: "review", taskId: task.id });
        }
      }
    } else if (ev.type === "catatan" && ev.note_id) {
      const { data: note } = await asUser
        .from("notes")
        .select("id, kind, body, card_id, team_id, author_id, mentions, cards(title)")
        .eq("id", ev.note_id)
        .maybeSingle();
      if (!note || note.author_id !== me.id) continue;
      // deno-lint-ignore no-explicit-any
      const lomba = (note as any).cards?.title ?? "lomba";
      const text = String(note.body ?? "");
      const short = text.length > 120 ? `${text.slice(0, 117)}...` : text;
      // Hanya orang yang memang bisa melihat lomba ini yang boleh dikirimi.
      const { data: members } = await admin
        .from("team_members")
        .select("user_id")
        .eq("team_id", note.team_id)
        .eq("status", "aktif");
      const { data: access } = await admin.from("card_access").select("user_id").eq("card_id", note.card_id);
      const allowed = new Set([...(members ?? []), ...(access ?? [])].map((r) => r.user_id as string));
      let mentioned: string[] = [];
      try {
        const parsed = JSON.parse(String(note.mentions ?? "[]"));
        if (Array.isArray(parsed)) mentioned = parsed.filter((v) => typeof v === "string" && allowed.has(v));
      } catch {
        mentioned = [];
      }
      const mentionIds = unique(mentioned, me.id);
      if (mentionIds.length) {
        messages.push({ users: mentionIds, title: `Kamu disebut di ${lomba}`, body: short, cardId: note.card_id, jenis: "sebutan", noteId: note.id });
      }
      if (note.kind === "keputusan") {
        const rest = unique([...allowed].filter((id) => !mentionIds.includes(id)), me.id);
        if (rest.length) messages.push({ users: rest, title: `Keputusan baru · ${lomba}`, body: short, cardId: note.card_id, jenis: "sebutan", noteId: note.id });
      }
    } else if (ev.type === "masukan" && ev.note_id) {
      const { data: note } = await asUser
        .from("notes")
        .select("id, kind, body, card_id, author_id, tasks(title, assignee_id, review_requested_by)")
        .eq("id", ev.note_id)
        .maybeSingle();
      if (!note || note.author_id !== me.id) continue;
      // deno-lint-ignore no-explicit-any
      const task = (note as any).tasks;
      const ids = unique([task?.assignee_id, task?.review_requested_by], me.id);
      if (!ids.length) continue;
      const text = String(note.body ?? "");
      messages.push({
        users: ids,
        title: note.kind === "masukan" ? "Masukan pembimbing" : "Komentar baru",
        body: `${task?.title ?? "Tugas"}: ${text.length > 120 ? `${text.slice(0, 117)}...` : text}`,
        cardId: note.card_id,
        jenis: "review",
        noteId: note.id,
      });
    }
  }
  if (!messages.length) return json({ sent: 0 });
  if (wantsTest) {
    const { count } = await admin.from("device_tokens").select("token", { count: "exact", head: true }).eq("user_id", me.id);
    if (!count) return json({ sent: 0, reason: "Token HP ini belum tersimpan di server" });
  }

  const accessToken = await googleAccessToken(sa);
  let sent = 0;
  for (const m of messages) {
    const { data: tokens } = await admin.from("device_tokens").select("token").in("user_id", m.users);
    for (const row of tokens ?? []) {
      const token = row.token as string;
      const res = await fetch(`https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`, {
        method: "POST",
        headers: { Authorization: `Bearer ${accessToken}`, "Content-Type": "application/json" },
        body: JSON.stringify({
          message: {
            token,
            notification: { title: m.title, body: m.body },
            data: { card_id: m.cardId, task_id: m.taskId ?? "", note_id: m.noteId ?? "", jenis: m.jenis },
            // Satu tag per tugas/catatan: notifikasi yang sama tidak menumpuk.
            android: {
              priority: "high",
              notification: { channel_id: m.jenis, tag: m.taskId ?? m.noteId ?? (m.cardId || "tes") },
            },
          },
        }),
      });
      if (res.ok) {
        sent++;
      } else {
        const detail = await res.text();
        // Token yang sudah tidak berlaku (app dihapus, data dibersihkan) dibuang.
        if (res.status === 404 || detail.includes("UNREGISTERED")) {
          await admin.from("device_tokens").delete().eq("token", token);
        }
      }
    }
  }
  if (wantsTest && !sent) return json({ sent, reason: "Server Firebase menolak pengiriman. Cek FCM_SERVICE_ACCOUNT" });
  return json({ sent });
});
