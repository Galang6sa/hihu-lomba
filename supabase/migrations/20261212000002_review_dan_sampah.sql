-- =====================================================================
-- Minta review pembimbing, pembersihan tempat sampah 30 hari, dan
-- pendaftaran token push per HP
-- =====================================================================

-- Anggota atau tamu bisa meminta pembimbing mereview satu tugas.
-- Pembimbing menjawab dengan catatan "masukan" yang ditautkan ke tugas itu
-- (pembimbing tidak bisa mengubah tugas, sesuai RLS), sehingga status
-- "sudah direview" dihitung dari ada tidaknya masukan setelah permintaan.
alter table public.tasks
  add column if not exists review_requested_at timestamptz,
  add column if not exists review_requested_by uuid references public.profiles (id) on delete set null;

-- Peminta review dicatat dari sesi login, bukan dari isian app.
create or replace function public.enforce_review_request()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.review_requested_at is null then
    new.review_requested_by := null;
  elsif tg_op = 'INSERT' or new.review_requested_at is distinct from old.review_requested_at then
    new.review_requested_by := coalesce(auth.uid(), new.review_requested_by);
  else
    -- Permintaan tidak berubah: peminta lama tidak bisa ditimpa dari app.
    new.review_requested_by := old.review_requested_by;
  end if;
  return new;
end;
$$;

drop trigger if exists enforce_review_request on public.tasks;
create trigger enforce_review_request before insert or update on public.tasks
  for each row execute function public.enforce_review_request();

-- Lomba di tempat sampah (deleted_at terisi oleh ketua) dihapus permanen
-- setelah 30 hari. Berkas unggahannya di Storage tidak ikut terhapus oleh
-- fungsi ini; hapus permanen dari app menghapus berkasnya lebih dulu.
create or replace function public.purge_deleted_cards()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_count integer;
begin
  delete from public.cards where deleted_at < now() - interval '30 days';
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

revoke execute on function public.purge_deleted_cards() from public, anon, authenticated;

-- Jadwal harian lewat pg_cron jika tersedia (Supabase menyediakannya).
-- Di Postgres tanpa pg_cron (mis. tes lokal) bagian ini dilewati.
do $$
begin
  if exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    create extension if not exists pg_cron;
    perform cron.schedule('hapus-lomba-30-hari', '17 20 * * *', 'select public.purge_deleted_cards()');
  else
    raise notice 'pg_cron tidak tersedia; pembersihan 30 hari tidak dijadwalkan';
  end if;
exception when others then
  raise notice 'Jadwal pembersihan dilewati: %', sqlerrm;
end;
$$;

-- ---------------------------------------------------------------------
-- Token push (FCM). Satu token = satu HP. Jika HP yang sama dipakai login
-- akun lain, token dipindah ke akun yang sedang login. Ditulis lewat RPC
-- karena RLS tidak mengizinkan mengambil alih baris milik akun lain.
-- ---------------------------------------------------------------------
create or replace function public.register_device_token(p_token text, p_platform text default 'android')
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid := (select auth.uid());
begin
  if v_user is null then
    raise exception 'Belum login' using errcode = '42501';
  end if;
  if p_token is null or length(p_token) < 20 or length(p_token) > 4096 then
    raise exception 'Token push tidak valid' using errcode = '22023';
  end if;
  insert into public.device_tokens (user_id, token, platform, updated_at)
  values (v_user, p_token, coalesce(nullif(p_platform, ''), 'android'), now())
  on conflict (token) do update
    set user_id = excluded.user_id, platform = excluded.platform, updated_at = now();
end;
$$;

revoke execute on function public.register_device_token(text, text) from public, anon;
grant execute on function public.register_device_token(text, text) to authenticated;

-- Melepas token milik sendiri saat logout.
grant select, delete on public.device_tokens to authenticated;
