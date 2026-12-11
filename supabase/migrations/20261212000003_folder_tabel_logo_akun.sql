-- =====================================================================
-- Gelombang 12 Des:
--   * folder berkas bertingkat (menggantikan kategori tetap)
--   * tabel objektif (kriteria + hadiah) dan logo lomba/tim, disimpan di baris
--   * tanggal mulai tugas (untuk Gantt)
--   * @mention di catatan
--   * antrean pembersihan berkas Storage
--   * hapus akun dari dalam app
-- =====================================================================

-- ---------------------------------------------------------------------
-- Folder berkas bertingkat
-- ---------------------------------------------------------------------
create table public.file_folders (
  id uuid primary key default gen_random_uuid(),
  card_id uuid not null references public.cards (id) on delete cascade,
  team_id uuid not null references public.teams (id) on delete cascade,
  parent_id uuid references public.file_folders (id) on delete cascade,
  name text not null check (char_length(name) between 1 and 80),
  position integer not null default 0,
  created_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index file_folders_card on public.file_folders (card_id);
create index file_folders_parent on public.file_folders (parent_id);

-- Folder induk harus di lomba yang sama dan tidak boleh membentuk lingkaran.
create or replace function public.enforce_folder_rules()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_cursor uuid := new.parent_id;
  v_depth integer := 0;
begin
  if tg_op = 'INSERT' then
    new.created_by := coalesce(auth.uid(), new.created_by);
  end if;
  if new.parent_id is not null and not exists (
    select 1 from public.file_folders p where p.id = new.parent_id and p.card_id = new.card_id
  ) then
    raise exception 'Folder induk bukan milik lomba ini' using errcode = '23514';
  end if;
  while v_cursor is not null loop
    if v_cursor = new.id then
      raise exception 'Folder tidak bisa dipindah ke dalam dirinya sendiri' using errcode = '23514';
    end if;
    v_depth := v_depth + 1;
    if v_depth > 12 then
      raise exception 'Folder terlalu dalam (maksimal 12 tingkat)' using errcode = '23514';
    end if;
    select parent_id into v_cursor from public.file_folders where id = v_cursor;
  end loop;
  return new;
end;
$$;

create trigger enforce_folder_rules before insert or update on public.file_folders
  for each row execute function public.enforce_folder_rules();
create trigger enforce_card_child before insert or update on public.file_folders
  for each row execute function public.enforce_card_child();
create trigger touch_updated_at before update on public.file_folders
  for each row execute function public.touch_updated_at();

alter table public.file_folders enable row level security;
create policy file_folders_select on public.file_folders for select to authenticated
  using (public.can_view_card(card_id, team_id));
create policy file_folders_write on public.file_folders for all to authenticated
  using (public.can_write_card(card_id, team_id)) with check (public.can_write_card(card_id, team_id));
revoke all on public.file_folders from anon;
grant select, insert, update, delete on public.file_folders to authenticated;
grant all on public.file_folders to service_role;

alter table public.files
  add column if not exists folder_id uuid references public.file_folders (id) on delete set null;
create index if not exists files_folder on public.files (folder_id);

-- Folder berkas harus di lomba yang sama dengan berkasnya.
create or replace function public.enforce_file_folder()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.folder_id is not null and not exists (
    select 1 from public.file_folders f where f.id = new.folder_id and f.card_id = new.card_id
  ) then
    raise exception 'Folder bukan milik lomba ini' using errcode = '23514';
  end if;
  return new;
end;
$$;

create trigger enforce_file_folder before insert or update on public.files
  for each row execute function public.enforce_file_folder();

-- Berkas lama: kategori menjadi folder dengan nama yang sama.
with cats(category, name, position) as (
  values ('administrasi', 'Administrasi', 0), ('referensi', 'Referensi', 1),
         ('data_primer', 'Data primer', 2), ('data_sekunder', 'Data sekunder', 3),
         ('lampiran', 'Lampiran', 4), ('dokumentasi', 'Dokumentasi', 5)
), used as (
  select distinct f.card_id, f.team_id, f.category from public.files f where f.deleted_at is null
)
insert into public.file_folders (card_id, team_id, name, position)
select u.card_id, u.team_id, c.name, c.position
from used u join cats c on c.category = u.category;

update public.files f
   set folder_id = ff.id
  from public.file_folders ff,
       (values ('administrasi', 'Administrasi'), ('referensi', 'Referensi'),
               ('data_primer', 'Data primer'), ('data_sekunder', 'Data sekunder'),
               ('lampiran', 'Lampiran'), ('dokumentasi', 'Dokumentasi')) as c(category, name)
 where f.folder_id is null and f.deleted_at is null
   and c.category = f.category
   and ff.card_id = f.card_id and ff.parent_id is null and ff.name = c.name;

-- ---------------------------------------------------------------------
-- Tabel objektif, logo, tanggal mulai, mention
-- ---------------------------------------------------------------------
-- Tabel kriteria dan hadiah disimpan sebagai JSON di baris lomba: jarang
-- diubah bersamaan, dan ikut sinkron/offline tanpa tabel baru.
alter table public.cards
  add column if not exists criteria_table text check (criteria_table is null or char_length(criteria_table) <= 20000),
  add column if not exists prizes_table text check (prizes_table is null or char_length(prizes_table) <= 10000),
  add column if not exists logo_data text check (logo_data is null or char_length(logo_data) <= 120000);

-- Logo kecil (base64, maks. ±90 KB) disimpan di baris supaya tampil offline.
alter table public.teams
  add column if not exists logo_data text check (logo_data is null or char_length(logo_data) <= 120000);

alter table public.tasks
  add column if not exists starts_at timestamptz;

-- Daftar id pengguna yang disebut (@nama) di catatan, dalam JSON.
alter table public.notes
  add column if not exists mentions text check (mentions is null or char_length(mentions) <= 4000);

-- Catatan tetap tidak bisa diedit, termasuk daftar sebutannya.
create or replace function public.enforce_note_rules()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.author_id := coalesce(auth.uid(), new.author_id);
    return new;
  end if;

  if new.body is distinct from old.body
     or new.kind is distinct from old.kind
     or new.author_id is distinct from old.author_id
     or new.task_id is distinct from old.task_id
     or new.mentions is distinct from old.mentions
     or new.created_at is distinct from old.created_at then
    raise exception 'Catatan tidak bisa diedit; tambahkan catatan baru' using errcode = '23514';
  end if;

  if new.pinned_at is distinct from old.pinned_at and not public.can_write_card(old.card_id, old.team_id) then
    raise exception 'Pembimbing tidak bisa menyematkan catatan' using errcode = '42501';
  end if;

  if new.deleted_at is distinct from old.deleted_at
     and old.author_id is distinct from auth.uid()
     and not public.is_team_leader(old.team_id) then
    raise exception 'Hanya penulis atau ketua yang bisa menghapus catatan' using errcode = '42501';
  end if;

  return new;
end;
$$;

-- ---------------------------------------------------------------------
-- Antrean pembersihan Storage. Berkas unggahan yang dihapus (termasuk ikut
-- terhapus bersama lombanya) dicatat di sini, lalu Edge Function
-- "bersihkan-berkas" menghapusnya lewat Storage API.
-- ---------------------------------------------------------------------
create table public.storage_cleanup (
  path text primary key,
  created_at timestamptz not null default now()
);
alter table public.storage_cleanup enable row level security;
revoke all on public.storage_cleanup from anon, authenticated;
grant all on public.storage_cleanup to service_role;

create or replace function public.queue_storage_cleanup()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'DELETE' then
    if old.kind = 'upload' and old.storage_path is not null then
      insert into public.storage_cleanup (path) values (old.storage_path) on conflict do nothing;
    end if;
    return old;
  end if;
  if new.kind = 'upload' and new.storage_path is not null
     and new.deleted_at is not null and old.deleted_at is null then
    insert into public.storage_cleanup (path) values (new.storage_path) on conflict do nothing;
  end if;
  return new;
end;
$$;

create trigger queue_storage_cleanup after delete or update of deleted_at on public.files
  for each row execute function public.queue_storage_cleanup();

-- ---------------------------------------------------------------------
-- Hapus akun. Data tim tetap ada atas nama "Pengguna terhapus"; akun login
-- dihapus (soft delete) oleh Edge Function "hapus-akun" setelah ini sukses.
-- ---------------------------------------------------------------------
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
  update public.profiles set display_name = 'Pengguna terhapus', avatar_url = null where id = v_user;
end;
$$;

revoke execute on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;

-- ---------------------------------------------------------------------
-- Sinkron
-- ---------------------------------------------------------------------
alter publication powersync add table public.file_folders;
