-- =====================================================================
-- Skema inti app manajemen tim lomba
--
-- Prinsip (lihat docs/keputusan.md):
--   * Setiap tabel punya id uuid. Klien (PowerSync) boleh membuat id sendiri,
--     server memberi default kalau kosong.
--   * Setiap baris punya created_at, dan tabel yang bisa diubah punya updated_at.
--   * Izin hanya bersumber dari dua tabel: team_members (anggota tim) dan
--     card_access (akses khusus satu card: pembimbing atau tamu).
--   * Tabel anak card menyimpan team_id (didenormalisasi) supaya RLS dan
--     aturan sinkron PowerSync sederhana. Nilainya selalu ditimpa trigger dari
--     card induknya, jadi klien tidak bisa memalsukannya.
--   * Keluar tim, arsip, dan hapus = perubahan status, bukan hapus baris.
--   * Pelanggaran aturan memakai kode error kelas 23xxx atau 42501, supaya
--     konektor PowerSync membuang perubahan itu (dan memberi tahu pengguna)
--     alih-alih mencoba ulang selamanya.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Utilitas umum
-- ---------------------------------------------------------------------

create or replace function public.touch_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- Kode tim 6 karakter tanpa huruf/angka yang mirip (0/O, 1/I/L).
create or replace function public.generate_join_code()
returns text
language plpgsql
volatile
set search_path = ''
as $$
declare
  alphabet constant text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  raw bytea := decode(replace(gen_random_uuid()::text, '-', ''), 'hex');
  result text := '';
  i int;
begin
  for i in 0..5 loop
    result := result || substr(alphabet, (get_byte(raw, i) % length(alphabet)) + 1, 1);
  end loop;
  return result;
end;
$$;

-- Token undangan acak (64 karakter hex).
create or replace function public.generate_invite_token()
returns text
language sql
volatile
set search_path = ''
as $$
  select replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '');
$$;

-- ---------------------------------------------------------------------
-- Tabel
-- ---------------------------------------------------------------------

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null default '',
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.teams (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 80),
  join_code text not null unique default public.generate_join_code(),
  created_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.team_members (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references public.teams (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  role text not null default 'anggota' check (role in ('ketua', 'anggota')),
  status text not null default 'aktif' check (status in ('aktif', 'keluar')),
  joined_at timestamptz not null default now(),
  left_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (team_id, user_id)
);

create table public.cards (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references public.teams (id) on delete cascade,
  title text not null check (char_length(title) between 1 and 160),
  organizer text,
  guidebook_url text,
  kind text not null default 'lainnya'
    check (kind in ('karya_tulis', 'hackathon', 'bisnis', 'lainnya')),
  status text not null default 'diincar'
    check (status in ('diincar', 'persiapan', 'berjalan', 'selesai')),
  result text check (result in ('juara', 'finalis', 'tidak_lolos', 'batal')),
  result_rank int check (result_rank > 0),
  target text,
  criteria text,
  main_idea text,
  archived_at timestamptz,
  deleted_at timestamptz,
  created_by uuid references public.profiles (id) on delete set null,
  updated_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- Card selesai wajib punya hasil.
  constraint cards_result_required check (status <> 'selesai' or result is not null)
);

create table public.invites (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references public.teams (id) on delete cascade,
  card_id uuid references public.cards (id) on delete cascade,
  kind text not null check (kind in ('anggota', 'pembimbing', 'tamu')),
  token text not null unique default public.generate_invite_token(),
  created_by uuid references public.profiles (id) on delete set null,
  expires_at timestamptz not null default now() + interval '7 days',
  revoked_at timestamptz,
  used_count int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- Undangan pembimbing dan tamu selalu terikat ke satu card; undangan anggota tidak.
  constraint invites_card_matches_kind check ((kind = 'anggota') = (card_id is null))
);

-- Pin card bersifat pribadi per pengguna.
create table public.card_pins (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  card_id uuid not null references public.cards (id) on delete cascade,
  team_id uuid not null references public.teams (id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (user_id, card_id)
);

-- Peserta card = label (filter "lomba saya", penugasan), bukan pembatas akses.
create table public.card_participants (
  id uuid primary key default gen_random_uuid(),
  card_id uuid not null references public.cards (id) on delete cascade,
  team_id uuid not null references public.teams (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (card_id, user_id)
);

-- Akses khusus satu card untuk orang di luar tim:
--   pembimbing : lihat + komentar/masukan pada card ini saja
--   tamu       : anggota khusus lomba ini (mis. teman beda jurusan); bisa
--                menulis to-do, catatan, tahap, dan file di card ini saja
create table public.card_access (
  id uuid primary key default gen_random_uuid(),
  card_id uuid not null references public.cards (id) on delete cascade,
  team_id uuid not null references public.teams (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  role text not null check (role in ('pembimbing', 'tamu')),
  added_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  unique (card_id, user_id)
);

-- Timeline tahapan lomba. "Lolos tahap" dicatat di sini, bukan di status card.
create table public.card_stages (
  id uuid primary key default gen_random_uuid(),
  card_id uuid not null references public.cards (id) on delete cascade,
  team_id uuid not null references public.teams (id) on delete cascade,
  title text not null check (char_length(title) between 1 and 120),
  due_at timestamptz,
  position int not null default 0,
  outcome text check (outcome in ('lolos', 'gugur')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.task_categories (
  id uuid primary key default gen_random_uuid(),
  card_id uuid not null references public.cards (id) on delete cascade,
  team_id uuid not null references public.teams (id) on delete cascade,
  name text not null check (char_length(name) between 1 and 60),
  position int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  card_id uuid not null references public.cards (id) on delete cascade,
  team_id uuid not null references public.teams (id) on delete cascade,
  category_id uuid references public.task_categories (id) on delete set null,
  stage_id uuid references public.card_stages (id) on delete set null,
  title text not null check (char_length(title) between 1 and 200),
  description text,
  assignee_id uuid references public.profiles (id) on delete set null,
  due_at timestamptz,
  done_at timestamptz,
  done_by uuid references public.profiles (id) on delete set null,
  -- Persyaratan (KTM, surat tugas, dst.): selesai otomatis saat file dilampirkan.
  requires_attachment boolean not null default false,
  created_by uuid references public.profiles (id) on delete set null,
  updated_by uuid references public.profiles (id) on delete set null,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Feed catatan, keputusan, masukan pembimbing, dan komentar. Isinya tidak
-- pernah diedit; yang boleh berubah hanya pinned_at dan deleted_at.
create table public.notes (
  id uuid primary key default gen_random_uuid(),
  card_id uuid not null references public.cards (id) on delete cascade,
  team_id uuid not null references public.teams (id) on delete cascade,
  task_id uuid references public.tasks (id) on delete cascade,
  kind text not null default 'catatan'
    check (kind in ('catatan', 'keputusan', 'masukan', 'komentar')),
  body text not null check (char_length(body) between 1 and 10000),
  pinned_at timestamptz,
  author_id uuid references public.profiles (id) on delete set null,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.files (
  id uuid primary key default gen_random_uuid(),
  card_id uuid not null references public.cards (id) on delete cascade,
  team_id uuid not null references public.teams (id) on delete cascade,
  task_id uuid references public.tasks (id) on delete set null,
  category text not null default 'lampiran'
    check (category in ('administrasi', 'referensi', 'data_primer', 'data_sekunder', 'lampiran', 'dokumentasi')),
  title text not null check (char_length(title) between 1 and 200),
  kind text not null check (kind in ('link', 'upload')),
  url text,
  storage_path text,
  size_bytes bigint,
  mime_type text,
  uploaded_by uuid references public.profiles (id) on delete set null,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint files_location check (
    (kind = 'link' and url is not null) or (kind = 'upload' and storage_path is not null)
  )
);

-- Ajakan ketemu: 2-4 pilihan waktu, anggota memilih.
create table public.meeting_polls (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references public.teams (id) on delete cascade,
  card_id uuid references public.cards (id) on delete cascade,
  title text not null check (char_length(title) between 1 and 120),
  closes_at timestamptz,
  decided_option_id uuid,
  created_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.meeting_poll_options (
  id uuid primary key default gen_random_uuid(),
  poll_id uuid not null references public.meeting_polls (id) on delete cascade,
  team_id uuid not null references public.teams (id) on delete cascade,
  starts_at timestamptz not null,
  ends_at timestamptz,
  created_at timestamptz not null default now()
);

alter table public.meeting_polls
  add constraint meeting_polls_decided_option_fk
  foreign key (decided_option_id) references public.meeting_poll_options (id) on delete set null;

create table public.meeting_poll_votes (
  id uuid primary key default gen_random_uuid(),
  poll_id uuid not null references public.meeting_polls (id) on delete cascade,
  option_id uuid not null references public.meeting_poll_options (id) on delete cascade,
  team_id uuid not null references public.teams (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (option_id, user_id)
);

-- Token FCM per perangkat. Tidak ikut sinkron PowerSync; ditulis langsung saat online.
create table public.device_tokens (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  token text not null unique,
  platform text not null default 'android',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- Indeks (untuk RLS dan query umum)
-- ---------------------------------------------------------------------

create index on public.team_members (user_id, status);
create index on public.cards (team_id);
create index on public.card_access (user_id);
create index on public.card_participants (user_id);
create index on public.card_stages (card_id);
create index on public.task_categories (card_id);
create index on public.tasks (card_id);
create index on public.tasks (team_id, assignee_id);
create index on public.notes (card_id, created_at);
create index on public.files (card_id);
create index on public.invites (team_id);
create index on public.meeting_polls (team_id);
create index on public.meeting_poll_options (poll_id);
create index on public.meeting_poll_votes (poll_id);

-- ---------------------------------------------------------------------
-- Fungsi izin (satu sumber kebenaran untuk semua kebijakan RLS)
-- ---------------------------------------------------------------------

create or replace function public.is_team_member(p_team_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.team_members m
    where m.team_id = p_team_id
      and m.user_id = auth.uid()
      and m.status = 'aktif'
  );
$$;

create or replace function public.is_team_leader(p_team_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.team_members m
    where m.team_id = p_team_id
      and m.user_id = auth.uid()
      and m.status = 'aktif'
      and m.role = 'ketua'
  );
$$;

create or replace function public.is_card_advisor(p_card_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.card_access a
    where a.card_id = p_card_id and a.user_id = auth.uid() and a.role = 'pembimbing'
  );
$$;

create or replace function public.is_card_guest(p_card_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.card_access a
    where a.card_id = p_card_id and a.user_id = auth.uid() and a.role = 'tamu'
  );
$$;

create or replace function public.has_card_access(p_card_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.card_access a
    where a.card_id = p_card_id and a.user_id = auth.uid()
  );
$$;

-- Melihat card: anggota tim, pembimbing, atau tamu card itu.
create or replace function public.can_view_card(p_card_id uuid, p_team_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select public.is_team_member(p_team_id) or public.has_card_access(p_card_id);
$$;

-- Menulis isi card: anggota tim atau tamu card itu (pembimbing hanya komentar).
create or replace function public.can_write_card(p_card_id uuid, p_team_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select public.is_team_member(p_team_id) or public.is_card_guest(p_card_id);
$$;

-- Daftar anggota tim boleh dilihat anggota, pembimbing, dan tamu dari tim itu
-- (perlu untuk nama dan penugasan).
create or replace function public.can_view_team_roster(p_team_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select public.is_team_member(p_team_id)
    or exists (
      select 1 from public.card_access a
      where a.team_id = p_team_id and a.user_id = auth.uid()
    );
$$;

-- Profil boleh dilihat oleh: diri sendiri, rekan setim (termasuk mantan anggota,
-- supaya nama di catatan lama tetap tampil), pembimbing/tamu card tim dan
-- sebaliknya, serta sesama pembimbing/tamu di card yang sama.
create or replace function public.can_view_profile(p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select p_user_id = auth.uid()
    or exists (
      select 1
      from public.team_members me
      join public.team_members other on other.team_id = me.team_id
      where me.user_id = auth.uid() and me.status = 'aktif'
        and other.user_id = p_user_id
    )
    or exists (
      select 1
      from public.team_members me
      join public.card_access adv on adv.team_id = me.team_id
      where me.user_id = auth.uid() and me.status = 'aktif'
        and adv.user_id = p_user_id
    )
    or exists (
      select 1
      from public.card_access mine
      join public.team_members other on other.team_id = mine.team_id
      where mine.user_id = auth.uid()
        and other.user_id = p_user_id
    )
    or exists (
      select 1
      from public.card_access mine
      join public.card_access other on other.card_id = mine.card_id
      where mine.user_id = auth.uid()
        and other.user_id = p_user_id
    );
$$;

-- ---------------------------------------------------------------------
-- Trigger integritas
-- ---------------------------------------------------------------------

-- Profil dibuat otomatis saat akun baru terdaftar (mis. lewat login Google).
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name, avatar_url)
  values (
    new.id,
    coalesce(
      new.raw_user_meta_data ->> 'full_name',
      new.raw_user_meta_data ->> 'name',
      split_part(coalesce(new.email, ''), '@', 1)
    ),
    new.raw_user_meta_data ->> 'avatar_url'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Tabel anak card: team_id selalu diambil dari card, card tidak boleh dipindah,
-- dan card yang diarsipkan/dihapus menjadi baca-saja.
create or replace function public.enforce_card_child()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_team uuid;
  v_archived timestamptz;
  v_deleted timestamptz;
begin
  if tg_op = 'UPDATE' then
    if new.card_id is distinct from old.card_id then
      raise exception 'Isi card tidak bisa dipindah ke card lain' using errcode = '23514';
    end if;
  end if;

  select c.team_id, c.archived_at, c.deleted_at
    into v_team, v_archived, v_deleted
  from public.cards c
  where c.id = new.card_id;

  if v_team is null then
    raise exception 'Card tidak ditemukan' using errcode = '23503';
  end if;
  if v_archived is not null or v_deleted is not null then
    raise exception 'Card sudah diarsipkan atau dihapus, isinya tidak bisa diubah' using errcode = '23514';
  end if;

  new.team_id := v_team;
  return new;
end;
$$;

-- Card: tim tidak boleh diganti, card arsip hanya bisa dipulihkan atau dibuang,
-- dan hanya ketua yang boleh memindahkan ke / mengeluarkan dari tempat sampah.
create or replace function public.enforce_card_rules()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.created_by := coalesce(auth.uid(), new.created_by);
    new.updated_by := new.created_by;
    if new.deleted_at is not null then
      raise exception 'Card baru tidak bisa langsung dihapus' using errcode = '23514';
    end if;
    return new;
  end if;

  if new.team_id is distinct from old.team_id then
    raise exception 'Card tidak bisa dipindah ke tim lain' using errcode = '23514';
  end if;

  if new.deleted_at is distinct from old.deleted_at and not public.is_team_leader(old.team_id) then
    raise exception 'Hanya ketua yang bisa menghapus atau memulihkan card' using errcode = '42501';
  end if;

  if old.archived_at is not null and new.archived_at is not null
     and new.deleted_at is not distinct from old.deleted_at then
    raise exception 'Card diarsipkan bersifat baca-saja; pulihkan dulu dari arsip' using errcode = '23514';
  end if;

  new.updated_by := coalesce(auth.uid(), new.updated_by);
  return new;
end;
$$;

-- To-do: catat siapa yang menyelesaikan dan siapa yang terakhir mengubah,
-- dan pastikan kategori/tahap berasal dari card yang sama.
create or replace function public.enforce_task_rules()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_check_assignee boolean;
begin
  if new.category_id is not null and not exists (
    select 1 from public.task_categories k where k.id = new.category_id and k.card_id = new.card_id
  ) then
    raise exception 'Kategori bukan milik card ini' using errcode = '23514';
  end if;

  if new.stage_id is not null and not exists (
    select 1 from public.card_stages s where s.id = new.stage_id and s.card_id = new.card_id
  ) then
    raise exception 'Tahap bukan milik card ini' using errcode = '23514';
  end if;

  -- Penugasan baru hanya ke anggota aktif (penugasan lama ke mantan anggota
  -- sudah dilepas oleh _release_member_tasks, jadi tidak diperiksa ulang).
  if new.assignee_id is not null then
    if tg_op = 'INSERT' then
      v_check_assignee := true;
    else
      v_check_assignee := new.assignee_id is distinct from old.assignee_id;
    end if;
    if v_check_assignee
       and not exists (
         select 1 from public.team_members m
         where m.team_id = new.team_id and m.user_id = new.assignee_id and m.status = 'aktif'
       )
       and not exists (
         select 1 from public.card_access a
         where a.card_id = new.card_id and a.user_id = new.assignee_id and a.role = 'tamu'
       ) then
      raise exception 'Tugas hanya bisa diberikan ke anggota aktif tim atau tamu lomba ini' using errcode = '23514';
    end if;
  end if;

  if tg_op = 'INSERT' then
    new.created_by := coalesce(auth.uid(), new.created_by);
    if new.done_at is not null then
      new.done_by := coalesce(auth.uid(), new.done_by);
    end if;
  else
    if new.done_at is not null and old.done_at is null then
      new.done_by := coalesce(auth.uid(), new.done_by);
    elsif new.done_at is null then
      new.done_by := null;
    end if;
  end if;

  new.updated_by := coalesce(auth.uid(), new.updated_by);
  return new;
end;
$$;

-- Catatan bersifat "selalu menambah": isi tidak bisa diedit.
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

-- File: lampiran yang ditautkan ke persyaratan otomatis menyelesaikan to-do itu.
create or replace function public.enforce_file_rules()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.uploaded_by := coalesce(auth.uid(), new.uploaded_by);
  end if;
  if new.task_id is not null and not exists (
    select 1 from public.tasks t where t.id = new.task_id and t.card_id = new.card_id
  ) then
    raise exception 'To-do bukan milik card ini' using errcode = '23514';
  end if;
  return new;
end;
$$;

create or replace function public.complete_requirement_on_file()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.task_id is not null and new.deleted_at is null then
    update public.tasks
       set done_at = now(),
           done_by = new.uploaded_by
     where id = new.task_id
       and requires_attachment
       and done_at is null;
  end if;
  return null;
end;
$$;

-- Undangan: pembuat dicatat server; setelah dibuat hanya bisa dicabut.
create or replace function public.enforce_invite_rules()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.created_by := auth.uid();
    new.used_count := 0;
    new.revoked_at := null;
    if new.expires_at > now() + interval '30 days' then
      new.expires_at := now() + interval '30 days';
    end if;
    if new.card_id is not null and not exists (
      select 1 from public.cards c where c.id = new.card_id and c.team_id = new.team_id
    ) then
      raise exception 'Card bukan milik tim ini' using errcode = '23514';
    end if;
    return new;
  end if;

  -- used_count hanya diubah oleh accept_invite; klien memang tidak punya
  -- izin kolom selain revoked_at (lihat bagian grant).
  if new.team_id is distinct from old.team_id
     or new.card_id is distinct from old.card_id
     or new.kind is distinct from old.kind
     or new.token is distinct from old.token
     or new.expires_at is distinct from old.expires_at
     or new.created_by is distinct from old.created_by then
    raise exception 'Undangan hanya bisa dicabut, tidak bisa diubah' using errcode = '23514';
  end if;
  return new;
end;
$$;

-- Polling ketemu: team_id opsi dan suara mengikuti polling-nya.
create or replace function public.enforce_poll_child()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_team uuid;
begin
  select p.team_id into v_team from public.meeting_polls p where p.id = new.poll_id;
  if v_team is null then
    raise exception 'Ajakan ketemu tidak ditemukan' using errcode = '23503';
  end if;
  new.team_id := v_team;
  if tg_table_name = 'meeting_poll_votes' then
    new.user_id := coalesce(auth.uid(), new.user_id);
    if not exists (
      select 1 from public.meeting_poll_options o where o.id = new.option_id and o.poll_id = new.poll_id
    ) then
      raise exception 'Pilihan waktu bukan milik ajakan ini' using errcode = '23514';
    end if;
  end if;
  return new;
end;
$$;

create or replace function public.enforce_poll_rules()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.created_by := coalesce(auth.uid(), new.created_by);
  elsif new.team_id is distinct from old.team_id then
    raise exception 'Ajakan ketemu tidak bisa dipindah tim' using errcode = '23514';
  end if;
  if new.card_id is not null and not exists (
    select 1 from public.cards c where c.id = new.card_id and c.team_id = new.team_id
  ) then
    raise exception 'Card bukan milik tim ini' using errcode = '23514';
  end if;
  if new.decided_option_id is not null and not exists (
    select 1 from public.meeting_poll_options o where o.id = new.decided_option_id and o.poll_id = new.id
  ) then
    raise exception 'Pilihan waktu bukan milik ajakan ini' using errcode = '23514';
  end if;
  return new;
end;
$$;

-- Pin dan peserta: team_id mengikuti card.
create or replace function public.enforce_card_link()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_team uuid;
begin
  select c.team_id into v_team from public.cards c where c.id = new.card_id;
  if v_team is null then
    raise exception 'Card tidak ditemukan' using errcode = '23503';
  end if;
  new.team_id := v_team;
  return new;
end;
$$;

-- Pasang trigger updated_at.
do $$
declare
  t text;
begin
  foreach t in array array[
    'profiles', 'teams', 'team_members', 'cards', 'invites', 'card_stages',
    'task_categories', 'tasks', 'notes', 'files', 'meeting_polls', 'device_tokens'
  ] loop
    execute format(
      'create trigger touch_updated_at before update on public.%I
         for each row execute function public.touch_updated_at()', t);
  end loop;
end;
$$;

create trigger enforce_card_rules before insert or update on public.cards
  for each row execute function public.enforce_card_rules();

create trigger enforce_card_child before insert or update on public.card_stages
  for each row execute function public.enforce_card_child();
create trigger enforce_card_child before insert or update on public.task_categories
  for each row execute function public.enforce_card_child();
create trigger enforce_card_child before insert or update on public.tasks
  for each row execute function public.enforce_card_child();
create trigger enforce_card_child before insert or update on public.notes
  for each row execute function public.enforce_card_child();
create trigger enforce_card_child before insert or update on public.files
  for each row execute function public.enforce_card_child();
create trigger enforce_card_child before insert or update on public.card_access
  for each row execute function public.enforce_card_child();

-- Tamu yang aksesnya dicabut: tugasnya yang belum selesai menjadi belum ditugaskan.
create or replace function public.release_card_access_tasks()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.tasks t
     set assignee_id = null
   where t.card_id = old.card_id
     and t.assignee_id = old.user_id
     and t.done_at is null
     and exists (
       select 1 from public.cards c
       where c.id = t.card_id and c.archived_at is null and c.deleted_at is null
     )
     -- Jika orang itu juga anggota aktif tim, penugasannya tetap sah.
     and not exists (
       select 1 from public.team_members m
       where m.team_id = old.team_id and m.user_id = old.user_id and m.status = 'aktif'
     );
  return null;
end;
$$;

create trigger release_card_access_tasks after delete on public.card_access
  for each row execute function public.release_card_access_tasks();

-- Nama trigger diurutkan alfabetis oleh Postgres: enforce_card_child berjalan
-- sebelum enforce_task_rules / enforce_note_rules / enforce_file_rules,
-- sehingga team_id sudah benar saat aturan berikutnya diperiksa.
create trigger enforce_task_rules before insert or update on public.tasks
  for each row execute function public.enforce_task_rules();
create trigger enforce_note_rules before insert or update on public.notes
  for each row execute function public.enforce_note_rules();
create trigger enforce_file_rules before insert or update on public.files
  for each row execute function public.enforce_file_rules();
create trigger complete_requirement_on_file after insert on public.files
  for each row execute function public.complete_requirement_on_file();

create trigger enforce_card_link before insert or update on public.card_pins
  for each row execute function public.enforce_card_link();
create trigger enforce_card_link before insert or update on public.card_participants
  for each row execute function public.enforce_card_link();

create trigger enforce_invite_rules before insert or update on public.invites
  for each row execute function public.enforce_invite_rules();

create trigger enforce_poll_rules before insert or update on public.meeting_polls
  for each row execute function public.enforce_poll_rules();
create trigger enforce_poll_child before insert or update on public.meeting_poll_options
  for each row execute function public.enforce_poll_child();
create trigger enforce_poll_child before insert or update on public.meeting_poll_votes
  for each row execute function public.enforce_poll_child();

-- ---------------------------------------------------------------------
-- Fungsi RPC (aksi yang wajib online dan menyentuh keanggotaan)
-- ---------------------------------------------------------------------

-- Pengguna yang keluar: tugas yang belum selesai jadi "belum ditugaskan".
create or replace function public._release_member_tasks(p_team_id uuid, p_user_id uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  update public.tasks t
     set assignee_id = null
   where t.team_id = p_team_id
     and t.assignee_id = p_user_id
     and t.done_at is null
     -- Card yang diarsipkan/dihapus bersifat baca-saja; penugasannya disimpan sebagai riwayat.
     and exists (
       select 1 from public.cards c
       where c.id = t.card_id and c.archived_at is null and c.deleted_at is null
     );
$$;

create or replace function public._active_leader_count(p_team_id uuid)
returns int
language sql
stable
security definer
set search_path = ''
as $$
  select count(*)::int from public.team_members
  where team_id = p_team_id and status = 'aktif' and role = 'ketua';
$$;

create or replace function public.create_team(p_name text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_team uuid;
  v_try int := 0;
begin
  if auth.uid() is null then
    raise exception 'Harus login' using errcode = '42501';
  end if;
  loop
    begin
      insert into public.teams (name, created_by, join_code)
      values (trim(p_name), auth.uid(), public.generate_join_code())
      returning id into v_team;
      exit;
    exception when unique_violation then
      v_try := v_try + 1;
      if v_try > 5 then raise; end if;
    end;
  end loop;

  insert into public.team_members (team_id, user_id, role, status)
  values (v_team, auth.uid(), 'ketua', 'aktif');
  return v_team;
end;
$$;

-- Masuk (atau masuk kembali) sebagai anggota. Tidak pernah menurunkan peran.
create or replace function public._join_team(p_team_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.team_members as tm (team_id, user_id, role, status)
  values (p_team_id, auth.uid(), 'anggota', 'aktif')
  on conflict (team_id, user_id) do update
    set status = 'aktif',
        role = case when tm.status = 'aktif' then tm.role else 'anggota' end,
        left_at = null,
        joined_at = case when tm.status = 'aktif' then tm.joined_at else now() end;
end;
$$;

create or replace function public.join_team_by_code(p_code text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_team uuid;
begin
  if auth.uid() is null then
    raise exception 'Harus login' using errcode = '42501';
  end if;
  select id into v_team from public.teams where join_code = upper(trim(p_code));
  if v_team is null then
    raise exception 'Kode tim tidak ditemukan' using errcode = 'P0002';
  end if;
  perform public._join_team(v_team);
  return v_team;
end;
$$;

create or replace function public.accept_invite(p_token text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_inv public.invites;
begin
  if auth.uid() is null then
    raise exception 'Harus login' using errcode = '42501';
  end if;
  select * into v_inv from public.invites where token = trim(p_token) for update;
  if v_inv.id is null or v_inv.revoked_at is not null or v_inv.expires_at < now() then
    raise exception 'Undangan tidak berlaku atau sudah kedaluwarsa' using errcode = 'P0002';
  end if;
  -- Undangan pembimbing/tamu bersifat pribadi: hanya bisa dipakai sekali, supaya
  -- orang yang aksesnya sudah dicabut tidak bisa masuk lagi dengan token lama.
  if v_inv.kind <> 'anggota' and v_inv.used_count > 0 then
    raise exception 'Undangan ini sudah dipakai. Minta undangan baru.' using errcode = 'P0002';
  end if;

  if v_inv.kind = 'anggota' then
    perform public._join_team(v_inv.team_id);
  else
    -- Pembimbing atau tamu untuk satu card. Undangan terbaru menentukan perannya.
    insert into public.card_access (card_id, team_id, user_id, role, added_by)
    values (v_inv.card_id, v_inv.team_id, auth.uid(), v_inv.kind, v_inv.created_by)
    on conflict (card_id, user_id) do update set role = excluded.role;
  end if;

  update public.invites set used_count = used_count + 1 where id = v_inv.id;
  return jsonb_build_object('team_id', v_inv.team_id, 'card_id', v_inv.card_id, 'kind', v_inv.kind);
end;
$$;

create or replace function public.leave_team(p_team_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_me public.team_members;
  v_active int;
begin
  select * into v_me from public.team_members
  where team_id = p_team_id and user_id = auth.uid() and status = 'aktif'
  for update;
  if v_me.id is null then
    raise exception 'Kamu bukan anggota aktif tim ini' using errcode = '42501';
  end if;

  select count(*) into v_active from public.team_members
  where team_id = p_team_id and status = 'aktif';

  if v_me.role = 'ketua' and public._active_leader_count(p_team_id) = 1 and v_active > 1 then
    raise exception 'Tunjuk ketua lain dulu sebelum keluar' using errcode = '23514';
  end if;

  update public.team_members
     set status = 'keluar', left_at = now()
   where id = v_me.id;
  perform public._release_member_tasks(p_team_id, auth.uid());
end;
$$;

create or replace function public.remove_member(p_team_id uuid, p_user_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_team_leader(p_team_id) then
    raise exception 'Hanya ketua yang bisa mengeluarkan anggota' using errcode = '42501';
  end if;
  if p_user_id = auth.uid() then
    raise exception 'Gunakan "keluar dari tim" untuk diri sendiri' using errcode = '23514';
  end if;
  update public.team_members
     set status = 'keluar', left_at = now()
   where team_id = p_team_id and user_id = p_user_id and status = 'aktif';
  if not found then
    raise exception 'Anggota aktif tidak ditemukan' using errcode = 'P0002';
  end if;
  perform public._release_member_tasks(p_team_id, p_user_id);
end;
$$;

create or replace function public.set_member_role(p_team_id uuid, p_user_id uuid, p_role text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_current text;
begin
  if not public.is_team_leader(p_team_id) then
    raise exception 'Hanya ketua yang bisa mengubah peran' using errcode = '42501';
  end if;
  if p_role not in ('ketua', 'anggota') then
    raise exception 'Peran tidak dikenal' using errcode = '22023';
  end if;
  select role into v_current from public.team_members
  where team_id = p_team_id and user_id = p_user_id and status = 'aktif'
  for update;
  if v_current is null then
    raise exception 'Anggota aktif tidak ditemukan' using errcode = 'P0002';
  end if;
  if v_current = 'ketua' and p_role = 'anggota' and public._active_leader_count(p_team_id) = 1 then
    raise exception 'Tim harus punya minimal satu ketua' using errcode = '23514';
  end if;
  update public.team_members set role = p_role
  where team_id = p_team_id and user_id = p_user_id;
end;
$$;

create or replace function public.regenerate_join_code(p_team_id uuid)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_code text;
begin
  if not public.is_team_leader(p_team_id) then
    raise exception 'Hanya ketua yang bisa mengganti kode tim' using errcode = '42501';
  end if;
  loop
    v_code := public.generate_join_code();
    begin
      update public.teams set join_code = v_code where id = p_team_id;
      exit;
    exception when unique_violation then
      null;
    end;
  end loop;
  return v_code;
end;
$$;

-- ---------------------------------------------------------------------
-- Row Level Security
-- ---------------------------------------------------------------------

alter table public.profiles enable row level security;
alter table public.teams enable row level security;
alter table public.team_members enable row level security;
alter table public.cards enable row level security;
alter table public.invites enable row level security;
alter table public.card_pins enable row level security;
alter table public.card_participants enable row level security;
alter table public.card_access enable row level security;
alter table public.card_stages enable row level security;
alter table public.task_categories enable row level security;
alter table public.tasks enable row level security;
alter table public.notes enable row level security;
alter table public.files enable row level security;
alter table public.meeting_polls enable row level security;
alter table public.meeting_poll_options enable row level security;
alter table public.meeting_poll_votes enable row level security;
alter table public.device_tokens enable row level security;

-- profiles
create policy profiles_select on public.profiles for select to authenticated
  using (public.can_view_profile(id));
create policy profiles_update on public.profiles for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

-- teams (dibuat lewat RPC create_team, tidak ada insert/delete langsung)
create policy teams_select on public.teams for select to authenticated
  using (
    public.is_team_member(id)
    or exists (select 1 from public.card_access a where a.team_id = teams.id and a.user_id = (select auth.uid()))
  );
create policy teams_update on public.teams for update to authenticated
  using (public.is_team_leader(id)) with check (public.is_team_leader(id));

-- team_members: hanya baca; semua perubahan lewat RPC
create policy team_members_select on public.team_members for select to authenticated
  using (public.can_view_team_roster(team_id) or user_id = (select auth.uid()));

-- cards
create policy cards_select on public.cards for select to authenticated
  using (public.can_view_card(id, team_id));
create policy cards_insert on public.cards for insert to authenticated
  with check (public.is_team_member(team_id));
create policy cards_update on public.cards for update to authenticated
  using (public.can_write_card(id, team_id)) with check (public.can_write_card(id, team_id));
create policy cards_delete on public.cards for delete to authenticated
  using (public.is_team_leader(team_id) and deleted_at is not null);

-- invites
create policy invites_select on public.invites for select to authenticated
  using (public.is_team_member(team_id));
create policy invites_insert on public.invites for insert to authenticated
  with check (public.is_team_member(team_id));
create policy invites_update on public.invites for update to authenticated
  using (public.is_team_leader(team_id) or created_by = (select auth.uid()))
  with check (public.is_team_member(team_id));

-- card_pins (pribadi)
create policy card_pins_select on public.card_pins for select to authenticated
  using (user_id = (select auth.uid()));
create policy card_pins_insert on public.card_pins for insert to authenticated
  with check (user_id = (select auth.uid()) and public.can_view_card(card_id, team_id));
create policy card_pins_delete on public.card_pins for delete to authenticated
  using (user_id = (select auth.uid()));
-- Kebijakan update dibutuhkan agar upsert dari konektor PowerSync tidak gagal
-- saat baris yang sama dikirim ulang.
create policy card_pins_update on public.card_pins for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- card_participants
create policy card_participants_select on public.card_participants for select to authenticated
  using (public.can_view_card(card_id, team_id));
create policy card_participants_insert on public.card_participants for insert to authenticated
  with check (
    public.can_write_card(card_id, team_id)
    and (
      exists (
        select 1 from public.team_members m
        where m.team_id = card_participants.team_id
          and m.user_id = card_participants.user_id
          and m.status = 'aktif'
      )
      or exists (
        select 1 from public.card_access a
        where a.card_id = card_participants.card_id
          and a.user_id = card_participants.user_id
          and a.role = 'tamu'
      )
    )
  );
create policy card_participants_delete on public.card_participants for delete to authenticated
  using (public.can_write_card(card_id, team_id));
create policy card_participants_update on public.card_participants for update to authenticated
  using (public.can_write_card(card_id, team_id)) with check (public.can_write_card(card_id, team_id));

-- card_access (biasanya lewat accept_invite; anggota tim boleh mencabut,
-- pembimbing/tamu boleh mundur sendiri)
create policy card_access_select on public.card_access for select to authenticated
  using (public.can_view_card(card_id, team_id));
create policy card_access_insert on public.card_access for insert to authenticated
  with check (public.is_team_member(team_id));
create policy card_access_delete on public.card_access for delete to authenticated
  using (public.is_team_member(team_id) or user_id = (select auth.uid()));
create policy card_access_update on public.card_access for update to authenticated
  using (public.is_team_member(team_id)) with check (public.is_team_member(team_id));

-- Isi card: semua yang bisa melihat card boleh membaca; anggota tim dan tamu menulis.
create policy card_stages_select on public.card_stages for select to authenticated
  using (public.can_view_card(card_id, team_id));
create policy card_stages_write on public.card_stages for all to authenticated
  using (public.can_write_card(card_id, team_id)) with check (public.can_write_card(card_id, team_id));

create policy task_categories_select on public.task_categories for select to authenticated
  using (public.can_view_card(card_id, team_id));
create policy task_categories_write on public.task_categories for all to authenticated
  using (public.can_write_card(card_id, team_id)) with check (public.can_write_card(card_id, team_id));

create policy tasks_select on public.tasks for select to authenticated
  using (public.can_view_card(card_id, team_id));
create policy tasks_write on public.tasks for all to authenticated
  using (public.can_write_card(card_id, team_id)) with check (public.can_write_card(card_id, team_id));

create policy files_select on public.files for select to authenticated
  using (public.can_view_card(card_id, team_id));
create policy files_write on public.files for all to authenticated
  using (public.can_write_card(card_id, team_id)) with check (public.can_write_card(card_id, team_id));

-- notes: pembimbing boleh menambah komentar/masukan; tidak ada hapus baris.
create policy notes_select on public.notes for select to authenticated
  using (public.can_view_card(card_id, team_id));
create policy notes_insert on public.notes for insert to authenticated
  with check (
    author_id = (select auth.uid())
    and (
      public.can_write_card(card_id, team_id)
      or (public.is_card_advisor(card_id) and kind in ('komentar', 'masukan'))
    )
  );
create policy notes_update on public.notes for update to authenticated
  using (public.can_write_card(card_id, team_id) or author_id = (select auth.uid()))
  with check (public.can_write_card(card_id, team_id) or author_id = (select auth.uid()));

-- Ajakan ketemu: khusus anggota tim
create policy meeting_polls_all on public.meeting_polls for all to authenticated
  using (public.is_team_member(team_id)) with check (public.is_team_member(team_id));
create policy meeting_poll_options_all on public.meeting_poll_options for all to authenticated
  using (public.is_team_member(team_id)) with check (public.is_team_member(team_id));
create policy meeting_poll_votes_select on public.meeting_poll_votes for select to authenticated
  using (public.is_team_member(team_id));
create policy meeting_poll_votes_insert on public.meeting_poll_votes for insert to authenticated
  with check (public.is_team_member(team_id) and user_id = (select auth.uid()));
create policy meeting_poll_votes_delete on public.meeting_poll_votes for delete to authenticated
  using (user_id = (select auth.uid()));
create policy meeting_poll_votes_update on public.meeting_poll_votes for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- device_tokens (pribadi)
create policy device_tokens_all on public.device_tokens for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- ---------------------------------------------------------------------
-- Izin eksplisit (project Supabase baru tidak membuka tabel ke Data API
-- secara otomatis). anon tidak mendapat akses apa pun.
-- ---------------------------------------------------------------------

-- Supabase (terutama project lama) memberi anon dan authenticated hak penuh
-- secara default atas tabel dan fungsi baru di schema public. Cabut dulu semua,
-- lalu beri hanya yang dibutuhkan. Tanpa ini, fungsi internal seperti
-- _join_team bisa dipanggil siapa pun lewat RPC.
revoke all on all tables in schema public from anon, authenticated;
revoke execute on all functions in schema public from public, anon, authenticated;

grant usage on schema public to authenticated, service_role;

grant select, update on public.profiles to authenticated;
grant select, update on public.teams to authenticated;
grant select on public.team_members to authenticated;
-- Undangan dibuat dan dicabut langsung lewat Supabase (online), bukan lewat
-- antrian PowerSync. Setelah dibuat, satu-satunya kolom yang boleh diubah
-- klien adalah revoked_at.
grant select, insert on public.invites to authenticated;
grant update (revoked_at) on public.invites to authenticated;

grant select, insert, update, delete on
  public.cards, public.card_pins, public.card_participants,
  public.card_access, public.card_stages, public.task_categories, public.tasks,
  public.notes, public.files, public.meeting_polls, public.meeting_poll_options,
  public.meeting_poll_votes, public.device_tokens
  to authenticated;

grant all on all tables in schema public to service_role;

-- Fungsi: hanya yang dibutuhkan klien (kebijakan RLS memanggil fungsi izin
-- atas nama pengguna, jadi fungsi izin harus bisa dieksekusi authenticated).
grant execute on function
  public.generate_join_code(),
  public.generate_invite_token(),
  public.is_team_member(uuid),
  public.is_team_leader(uuid),
  public.is_card_advisor(uuid),
  public.is_card_guest(uuid),
  public.has_card_access(uuid),
  public.can_view_card(uuid, uuid),
  public.can_write_card(uuid, uuid),
  public.can_view_team_roster(uuid),
  public.can_view_profile(uuid),
  public.create_team(text),
  public.join_team_by_code(text),
  public.accept_invite(text),
  public.leave_team(uuid),
  public.remove_member(uuid, uuid),
  public.set_member_role(uuid, uuid, text),
  public.regenerate_join_code(uuid)
  to authenticated;

grant execute on all functions in schema public to service_role;
