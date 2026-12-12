-- =====================================================================
-- Gelombang revisi 12 Des 2026
--   * card_stages.starts_at: tahap bisa punya periode (mis. 7-14 Sep),
--     tampil sebagai batang panjang di Gantt dan kalender
--   * profiles.avatar_data / avatar_preset: foto profil dari galeri atau
--     karakter trio, terlihat oleh rekan setim
--   * disband_team(): ketua membubarkan tim beserta seluruh isinya
-- =====================================================================

-- ---------------------------------------------------------------------
-- Periode tahap
-- ---------------------------------------------------------------------
alter table public.card_stages add column starts_at timestamptz;

-- ---------------------------------------------------------------------
-- Foto profil
-- ---------------------------------------------------------------------
-- avatar_data: JPEG kecil (256 px) dalam base64, disinkronkan ke rekan setim.
-- avatar_preset: "<maskot>:<warna>", mis. "semi:lime".
alter table public.profiles
  add column avatar_data text check (avatar_data is null or char_length(avatar_data) <= 90000),
  add column avatar_preset text check (avatar_preset is null or avatar_preset ~ '^[a-z]{2,12}:[a-z]{2,12}$');

create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid := (select auth.uid());
  r record;
begin
  if v_user is null then
    raise exception 'Belum login' using errcode = '42501';
  end if;

  for r in
    select m.team_id, t.name
    from public.team_members m join public.teams t on t.id = m.team_id
    where m.user_id = v_user and m.status = 'aktif' and m.role = 'ketua'
  loop
    if public._active_leader_count(r.team_id) = 1
       and (select count(*) from public.team_members x where x.team_id = r.team_id and x.status = 'aktif') > 1 then
      raise exception 'Tunjuk ketua lain dulu di tim "%"', r.name using errcode = '23514';
    end if;
  end loop;

  for r in
    select team_id from public.team_members where user_id = v_user and status = 'aktif'
  loop
    update public.team_members set status = 'keluar', left_at = now()
     where team_id = r.team_id and user_id = v_user;
    perform public._release_member_tasks(r.team_id, v_user);
  end loop;

  delete from public.card_access where user_id = v_user;
  delete from public.card_pins where user_id = v_user;
  delete from public.device_tokens where user_id = v_user;
  update public.profiles
     set display_name = 'Pengguna terhapus', avatar_url = null, avatar_data = null, avatar_preset = null
   where id = v_user;
end;
$$;

-- ---------------------------------------------------------------------
-- Bubarkan tim
-- ---------------------------------------------------------------------
-- Hanya ketua, dan nama tim harus diketik ulang sebagai konfirmasi.
-- Semua lomba, tugas, catatan, folder, dan berkas tim ikut terhapus
-- (on delete cascade); berkas unggahan masuk antrean pembersihan Storage.
create or replace function public.disband_team(p_team_id uuid, p_confirm text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_name text;
begin
  if (select auth.uid()) is null then
    raise exception 'Belum login' using errcode = '42501';
  end if;
  select name into v_name from public.teams where id = p_team_id for update;
  if v_name is null then
    raise exception 'Tim tidak ditemukan' using errcode = '42501';
  end if;
  if not public.is_team_leader(p_team_id) then
    raise exception 'Hanya ketua yang bisa membubarkan tim' using errcode = '42501';
  end if;
  if lower(btrim(coalesce(p_confirm, ''))) <> lower(btrim(v_name)) then
    raise exception 'Ketik nama tim persis untuk membubarkannya' using errcode = '22023';
  end if;
  delete from public.teams where id = p_team_id;
end;
$$;

revoke execute on function public.disband_team(uuid, text) from public, anon;
grant execute on function public.disband_team(uuid, text) to authenticated;
