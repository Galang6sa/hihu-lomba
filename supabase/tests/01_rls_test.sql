-- Tes izin akses (RLS, trigger, RPC) per peran.
-- Dijalankan oleh supabase/tests/run_local.sh di Postgres lokal.
-- Pengguna: A = ketua, B = anggota, C = pembimbing card K1,
--           D = orang luar, E = anggota yang nanti jadi ketua,
--           F = tamu (anggota khusus lomba K1, bukan anggota tim).

\set ON_ERROR_STOP 1
\set QUIET 1
\pset tuples_only on

\set userA '11111111-1111-4111-8111-111111111111'
\set userB '22222222-2222-4222-8222-222222222222'
\set userC '33333333-3333-4333-8333-333333333333'
\set userD '44444444-4444-4444-8444-444444444444'
\set userE '55555555-5555-4555-8555-555555555555'
\set userF '66666666-6666-4666-8666-666666666666'
\set card1 'c1000000-0000-4000-8000-000000000001'
\set card2 'c2000000-0000-4000-8000-000000000002'
\set cat1 'ca000000-0000-4000-8000-000000000001'
\set stage1 '5a000000-0000-4000-8000-000000000001'
\set task1 'aa000000-0000-4000-8000-000000000001'
\set task2 'aa000000-0000-4000-8000-000000000002'
\set req1 'aa000000-0000-4000-8000-000000000003'
\set note1 'ee000000-0000-4000-8000-000000000001'
\set note2 'ee000000-0000-4000-8000-000000000002'

-- ------------------------------------------------------------------
-- Alat bantu tes
-- ------------------------------------------------------------------
create schema tes;
grant usage on schema tes to authenticated, anon;

create function tes.expect_error(p_sql text, p_state text, p_label text)
returns void language plpgsql as $$
begin
  begin
    execute p_sql;
  exception when others then
    if p_state is not null and sqlstate <> p_state then
      raise exception 'GAGAL [%]: kode % (%), diharapkan %', p_label, sqlstate, sqlerrm, p_state;
    end if;
    raise notice 'OK   [%] ditolak (%): %', p_label, sqlstate, sqlerrm;
    return;
  end;
  raise exception 'GAGAL [%]: seharusnya ditolak tetapi berhasil', p_label;
end $$;

create function tes.check(p_ok boolean, p_label text)
returns void language plpgsql as $$
begin
  if p_ok is not true then
    raise exception 'GAGAL [%]', p_label;
  end if;
  raise notice 'OK   [%]', p_label;
end $$;

grant execute on function tes.expect_error(text, text, text), tes.check(boolean, text) to authenticated, anon;

-- Akun dibuat oleh "Supabase Auth" (trigger membuat profil).
insert into auth.users (id, email, raw_user_meta_data) values
  (:'userA', 'ana@contoh.id', '{"full_name": "Ana Ketua"}'),
  (:'userB', 'budi@contoh.id', '{"full_name": "Budi Anggota"}'),
  (:'userC', 'citra@contoh.id', '{"full_name": "Bu Citra"}'),
  (:'userD', 'dodi@contoh.id', '{}'),
  (:'userE', 'eka@contoh.id', '{"name": "Eka"}'),
  (:'userF', 'fajar@contoh.id', '{"full_name": "Fajar Tamu"}');

select tes.check((select count(*) from public.profiles) = 6, 'profil dibuat otomatis untuk akun baru');
select tes.check((select display_name from public.profiles where id = :'userD') = 'dodi', 'nama profil jatuh ke awal email');

-- ------------------------------------------------------------------
-- A membuat tim dan card
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userA', false) as _ \gset
set role authenticated;

select public.create_team('Tim Hihu') as team \gset
select join_code from public.teams where id = :'team' \gset
select tes.check(length(:'join_code') = 6, 'kode tim 6 karakter');
select tes.check(public.is_team_leader(:'team'), 'pembuat tim menjadi ketua');

insert into public.cards (id, team_id, title, kind) values
  (:'card1', :'team', 'LKTI Nasional', 'karya_tulis'),
  (:'card2', :'team', 'Hackathon Kampus', 'hackathon');
select tes.check((select created_by from public.cards where id = :'card1') = :'userA', 'created_by diisi server');

insert into public.task_categories (id, card_id, team_id, name, position)
  values (:'cat1', :'card1', '00000000-0000-4000-8000-000000000000', 'Administrasi', 0);
select tes.check((select team_id from public.task_categories where id = :'cat1') = :'team',
  'team_id anak card ditimpa dari card (tidak bisa dipalsukan)');

insert into public.card_stages (id, card_id, team_id, title, due_at, position)
  values (:'stage1', :'card1', :'team', 'Pengumpulan abstrak', now() + interval '5 days', 0);

select tes.expect_error(format(
  'insert into public.tasks (id, card_id, team_id, title, assignee_id) values (%L, %L, %L, %L, %L)',
  :'task1', :'card1', :'team', 'Tulis bab 1', :'userB'), '23514', 'tidak bisa menugaskan orang yang bukan anggota');

select tes.expect_error(format(
  'update public.cards set status = %L where id = %L', 'selesai', :'card2'),
  '23514', 'card selesai wajib punya hasil');

-- ------------------------------------------------------------------
-- B masuk lewat kode tim
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;

select tes.expect_error(format('select public.join_team_by_code(%L)', 'XXXXXX'), 'P0002', 'kode tim salah ditolak');
select public.join_team_by_code(lower(:'join_code')) as _ \gset
select tes.check(public.is_team_member(:'team') and not public.is_team_leader(:'team'), 'B menjadi anggota biasa');
select tes.check((select count(*) from public.cards) = 2, 'anggota melihat semua card tim');

select tes.expect_error(format(
  'update public.team_members set role = %L where user_id = %L', 'ketua', :'userB'),
  '42501', 'anggota tidak bisa mengubah perannya sendiri');

-- ------------------------------------------------------------------
-- A membuat tugas untuk B, persyaratan, catatan, dan undangan pembimbing
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userA', false) as _ \gset
set role authenticated;

insert into public.tasks (id, card_id, team_id, category_id, stage_id, title, assignee_id)
  values (:'task1', :'card1', :'team', :'cat1', :'stage1', 'Tulis bab 1', :'userB');
insert into public.tasks (id, card_id, team_id, title, assignee_id)
  values (:'task2', :'card1', :'team', 'Rapikan daftar pustaka', :'userB');
insert into public.tasks (id, card_id, team_id, category_id, title, requires_attachment)
  values (:'req1', :'card1', :'team', :'cat1', 'Scan KTM semua anggota', true);

select tes.expect_error(format(
  'insert into public.tasks (card_id, team_id, category_id, title) values (%L, %L, %L, %L)',
  :'card2', :'team', :'cat1', 'Salah kategori'), '23514', 'kategori dari card lain ditolak');

insert into public.notes (id, card_id, team_id, kind, body)
  values (:'note1', :'card1', :'team', 'keputusan', 'Judul final: Energi terbarukan desa');

insert into public.invites (team_id, card_id, kind) values (:'team', :'card1', 'pembimbing')
  returning token as advisor_token \gset

-- ------------------------------------------------------------------
-- C (pembimbing) menerima undangan untuk K1 saja
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userC', false) as _ \gset
set role authenticated;

select public.accept_invite(:'advisor_token') as _ \gset
select tes.check(public.is_card_advisor(:'card1') and not public.is_team_member(:'team'), 'C menjadi pembimbing, bukan anggota');
select tes.check((select count(*) from public.cards) = 1, 'pembimbing hanya melihat card bimbingannya');
select tes.check((select count(*) from public.tasks) = 3, 'pembimbing melihat to-do card bimbingan');
select tes.check((select count(*) from public.notes) = 1, 'pembimbing melihat catatan card bimbingan');
select tes.check((select count(*) from public.team_members) = 2, 'pembimbing melihat daftar anggota tim (untuk nama)');
select tes.check((select count(*) from public.teams) = 1, 'pembimbing melihat nama tim');
select tes.check((select count(*) from public.profiles where id in (:'userA', :'userB')) = 2, 'pembimbing melihat nama anggota tim');

insert into public.notes (card_id, team_id, kind, body)
  values (:'card1', :'team', 'masukan', 'Perjelas metodologi di bab 3');
select tes.expect_error(format(
  'insert into public.notes (card_id, team_id, kind, body) values (%L, %L, %L, %L)',
  :'card1', :'team', 'keputusan', 'Ganti judul'), '42501', 'pembimbing tidak bisa menulis keputusan');
select tes.expect_error(format(
  'insert into public.tasks (card_id, team_id, title) values (%L, %L, %L)',
  :'card1', :'team', 'Tugas dari pembimbing'), '42501', 'pembimbing tidak bisa membuat to-do');
update public.tasks set title = 'Diubah pembimbing' where id = :'task1';
select tes.check((select title from public.tasks where id = :'task1') = 'Tulis bab 1', 'pembimbing tidak bisa mengubah to-do');
update public.notes set pinned_at = now() where id = :'note1';
select tes.check((select pinned_at is null from public.notes where id = :'note1'), 'pembimbing tidak bisa menyematkan catatan orang lain');
select tes.expect_error(format(
  'select public.accept_invite(%L)', 'token-palsu'), 'P0002', 'token undangan palsu ditolak');

-- ------------------------------------------------------------------
-- F (tamu): anggota khusus lomba K1, bisa menulis di K1 saja
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userA', false) as _ \gset
set role authenticated;
insert into public.invites (team_id, card_id, kind) values (:'team', :'card1', 'tamu')
  returning token as guest_token \gset
select tes.expect_error(format(
  'insert into public.invites (team_id, kind, card_id) values (%L, %L, null)', :'team', 'tamu'),
  '23514', 'undangan tamu wajib terikat ke satu card');

reset role; select set_config('request.jwt.claim.sub', :'userF', false) as _ \gset
set role authenticated;
select public.accept_invite(:'guest_token') as _ \gset
select tes.check(public.is_card_guest(:'card1') and not public.is_team_member(:'team'), 'F menjadi tamu K1, bukan anggota tim');
select tes.check((select count(*) from public.cards) = 1, 'tamu hanya melihat card lomba-nya');
select tes.check((select count(*) from public.team_members where status = 'aktif') = 2, 'tamu melihat daftar anggota tim');
insert into public.tasks (card_id, team_id, title, assignee_id)
  values (:'card1', :'team', 'Desain poster', :'userF') returning id as task_f \gset
insert into public.notes (card_id, team_id, kind, body)
  values (:'card1', :'team', 'keputusan', 'Poster pakai warna kampus');
select tes.expect_error(format(
  'insert into public.tasks (card_id, team_id, title) values (%L, %L, %L)', :'card2', :'team', 'Menyusup ke K2'),
  null, 'tamu tidak bisa menulis di card lain');
select tes.expect_error(format(
  'insert into public.invites (team_id, card_id, kind) values (%L, %L, %L)', :'team', :'card1', 'tamu'),
  '42501', 'tamu tidak bisa mengundang orang lain');
select tes.expect_error(format(
  'update public.notes set deleted_at = now() where id = %L', :'note1'),
  '42501', 'tamu tidak bisa menghapus catatan orang lain');
insert into storage.objects (bucket_id, name, owner)
  values ('card-files', :'team' || '/' || :'card1' || '/poster.png', :'userF');
select tes.check(true, 'tamu bisa mengunggah file ke card-nya');

-- ------------------------------------------------------------------
-- Hak bawaan Supabase sudah dicabut
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userD', false) as _ \gset
set role authenticated;
select tes.expect_error(format('select public._join_team(%L)', :'team'), '42501',
  'fungsi internal _join_team tidak bisa dipanggil klien');
select tes.expect_error(format('select public._release_member_tasks(%L, %L)', :'team', :'userB'), '42501',
  'fungsi internal _release_member_tasks tidak bisa dipanggil klien');
reset role;
set role anon;
select tes.expect_error('select count(*) from public.cards', '42501', 'anon tidak punya akses ke tabel');
select tes.expect_error('select public.create_team(''x'')', '42501', 'anon tidak bisa memanggil RPC');

-- ------------------------------------------------------------------
-- D (orang luar) tidak melihat apa-apa
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userD', false) as _ \gset
set role authenticated;

select tes.check((select count(*) from public.teams) = 0, 'orang luar tidak melihat tim');
select tes.check((select count(*) from public.cards) = 0, 'orang luar tidak melihat card');
select tes.check((select count(*) from public.tasks) = 0, 'orang luar tidak melihat to-do');
select tes.check((select count(*) from public.profiles) = 1, 'orang luar hanya melihat profilnya sendiri');
select tes.expect_error(format(
  'insert into public.cards (team_id, title) values (%L, %L)', :'team', 'Card penyusup'),
  '42501', 'orang luar tidak bisa membuat card di tim lain');
select tes.expect_error(format(
  'insert into public.invites (team_id, kind) values (%L, %L)', :'team', 'anggota'),
  '42501', 'orang luar tidak bisa membuat undangan');

-- ------------------------------------------------------------------
-- B: catatan bersifat selalu-menambah, persyaratan selesai saat file dilampirkan
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;

update public.notes set pinned_at = now() where id = :'note1';
select tes.check((select pinned_at is not null from public.notes where id = :'note1'), 'anggota bisa menyematkan keputusan');
select tes.expect_error(format(
  'update public.notes set body = %L where id = %L', 'Judul diganti diam-diam', :'note1'),
  '23514', 'isi catatan tidak bisa diedit');
select tes.expect_error(format(
  'update public.notes set deleted_at = now() where id = %L', :'note1'),
  '42501', 'anggota tidak bisa menghapus catatan orang lain');

insert into public.notes (id, card_id, team_id, body) values (:'note2', :'card1', :'team', 'Rapat Kamis jam 19.00');
update public.notes set deleted_at = now() where id = :'note2';
select tes.check((select deleted_at is not null from public.notes where id = :'note2'), 'penulis bisa menghapus catatannya sendiri');

insert into public.files (card_id, team_id, task_id, category, title, kind, url)
  values (:'card1', :'team', :'req1', 'administrasi', 'KTM tim', 'link', 'https://drive.google.com/contoh');
select tes.check((select done_at is not null and done_by = :'userB' from public.tasks where id = :'req1'),
  'persyaratan otomatis selesai saat lampiran ditambahkan');

update public.tasks set done_at = now() where id = :'task2';
select tes.check((select done_by = :'userB' from public.tasks where id = :'task2'), 'done_by diisi server');

-- Undangan anggota buatan B: hanya bisa dicabut, tidak bisa diperpanjang.
insert into public.invites (team_id, kind) values (:'team', 'anggota') returning id as member_invite \gset
select tes.expect_error(format(
  'update public.invites set expires_at = now() + interval %L where id = %L', '1 year', :'member_invite'),
  '42501', 'masa berlaku undangan tidak bisa diubah');
update public.invites set revoked_at = now() where id = :'member_invite';

-- Hapus card: hanya ketua.
select tes.expect_error(format(
  'update public.cards set deleted_at = now() where id = %L', :'card2'),
  '42501', 'anggota tidak bisa membuang card ke tempat sampah');

-- Pin bersifat pribadi.
insert into public.card_pins (user_id, card_id, team_id) values (:'userB', :'card1', :'team');

-- Konektor PowerSync mengirim perubahan sebagai upsert (INSERT ... ON CONFLICT DO UPDATE).
insert into public.tasks (id, card_id, team_id, title, assignee_id)
  values (:'task2', :'card1', :'team', 'Rapikan daftar pustaka (APA 7)', :'userB')
  on conflict (id) do update set title = excluded.title, assignee_id = excluded.assignee_id;
select tes.check((select title from public.tasks where id = :'task2') = 'Rapikan daftar pustaka (APA 7)',
  'upsert ala PowerSync berhasil untuk anggota');
insert into public.notes (id, card_id, team_id, kind, body)
  select id, card_id, team_id, kind, body from public.notes where id = :'note2'
  on conflict (id) do update set body = excluded.body, kind = excluded.kind;
select tes.check(true, 'upsert ulang catatan yang sama tidak ditolak');
insert into public.card_pins (user_id, card_id, team_id) values (:'userB', :'card1', :'team')
  on conflict (user_id, card_id) do update set team_id = excluded.team_id;
select tes.check(true, 'upsert ulang pin tidak ditolak');

-- ------------------------------------------------------------------
-- Penyimpanan file
-- ------------------------------------------------------------------
insert into storage.objects (bucket_id, name, owner)
  values ('card-files', :'team' || '/' || :'card1' || '/ktm.pdf', :'userB');
select tes.expect_error(format(
  'insert into storage.objects (bucket_id, name) values (%L, %L)', 'card-files', 'bukan-uuid/x/y.pdf'),
  '42501', 'jalur storage yang tidak valid ditolak');

reset role; select set_config('request.jwt.claim.sub', :'userC', false) as _ \gset
set role authenticated;
select tes.check((select count(*) from storage.objects) = 2, 'pembimbing bisa membaca file card bimbingan');
select tes.expect_error(format(
  'insert into storage.objects (bucket_id, name) values (%L, %L)', 'card-files', :'team' || '/' || :'card1' || '/c.pdf'),
  '42501', 'pembimbing tidak bisa mengunggah file');

reset role; select set_config('request.jwt.claim.sub', :'userD', false) as _ \gset
set role authenticated;
select tes.check((select count(*) from storage.objects) = 0, 'orang luar tidak bisa membaca file');
select tes.check((select count(*) from public.card_pins) = 0, 'pin orang lain tidak terlihat');

-- ------------------------------------------------------------------
-- A: arsip card membuat isinya baca-saja
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userA', false) as _ \gset
set role authenticated;

select tes.check((select count(*) from public.invites where revoked_at is not null) = 1, 'ketua melihat undangan yang dicabut');
update public.cards set archived_at = now() where id = :'card1';
select tes.expect_error(format(
  'insert into public.tasks (card_id, team_id, title) values (%L, %L, %L)', :'card1', :'team', 'Tugas baru'),
  '23514', 'card arsip menolak to-do baru');
select tes.expect_error(format(
  'update public.cards set title = %L where id = %L', 'Ganti judul', :'card1'),
  '23514', 'card arsip tidak bisa diedit');
update public.cards set archived_at = null where id = :'card1';
select tes.check((select archived_at is null from public.cards where id = :'card1'), 'card bisa dipulihkan dari arsip');

select tes.check((select assignee_id = :'userF' from public.tasks where id = :'task_f'), 'tugas bisa diberikan ke tamu');
delete from public.card_access where card_id = :'card1' and user_id = :'userF';
select tes.check((select assignee_id is null from public.tasks where id = :'task_f'),
  'tugas tamu yang dicabut aksesnya menjadi belum ditugaskan');

update public.cards set deleted_at = now() where id = :'card2';
delete from public.cards where id = :'card2';
select tes.check((select count(*) from public.cards where id = :'card2') = 0, 'ketua bisa menghapus permanen card di tempat sampah');

-- ------------------------------------------------------------------
-- Keluar tim dan aturan ketua
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userE', false) as _ \gset
set role authenticated;
select public.join_team_by_code(:'join_code') as _ \gset

-- Card arsip berisi tugas B, supaya keluar tim tetap berhasil walau card itu baca-saja.
reset role; select set_config('request.jwt.claim.sub', :'userA', false) as _ \gset
set role authenticated;
insert into public.cards (id, team_id, title) values ('c3000000-0000-4000-8000-000000000003', :'team', 'Lomba lama');
insert into public.tasks (card_id, team_id, title, assignee_id)
  values ('c3000000-0000-4000-8000-000000000003', :'team', 'Tugas lama', :'userB');
update public.cards set archived_at = now() where id = 'c3000000-0000-4000-8000-000000000003';

reset role; select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
select tes.expect_error(format(
  'select public.remove_member(%L, %L)', :'team', :'userE'), '42501', 'anggota tidak bisa mengeluarkan anggota lain');
select public.leave_team(:'team') as _ \gset
select tes.check(not public.is_team_member(:'team'), 'B sudah keluar');
select tes.check((select count(*) from public.cards) = 0, 'mantan anggota tidak melihat card lagi');
select tes.check((select count(*) from public.team_members where status = 'keluar') = 1, 'mantan anggota tetap melihat status keluarnya');

reset role; select set_config('request.jwt.claim.sub', :'userA', false) as _ \gset
set role authenticated;
select tes.check((select assignee_id is null from public.tasks where id = :'task1'),
  'to-do mantan anggota yang belum selesai menjadi belum ditugaskan');
select tes.check((select assignee_id = :'userB' from public.tasks where id = :'task2'),
  'to-do yang sudah selesai tetap tercatat atas nama mantan anggota');
select tes.check((select assignee_id = :'userB' from public.tasks where card_id = 'c3000000-0000-4000-8000-000000000003'),
  'penugasan di card arsip disimpan sebagai riwayat');
select tes.check((select display_name from public.profiles where id = :'userB') = 'Budi Anggota',
  'nama mantan anggota tetap terlihat di catatan lama');

select tes.expect_error(format('select public.leave_team(%L)', :'team'), '23514', 'ketua terakhir tidak bisa keluar selama ada anggota');
select tes.expect_error(format('select public.set_member_role(%L, %L, %L)', :'team', :'userA', 'anggota'),
  '23514', 'ketua terakhir tidak bisa turun jadi anggota');
select public.set_member_role(:'team', :'userE', 'ketua') as _ \gset
select public.leave_team(:'team') as _ \gset
select tes.check(not public.is_team_member(:'team'), 'A bisa keluar setelah ada ketua lain');

reset role; select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
select public.join_team_by_code(:'join_code') as _ \gset
select tes.check(public.is_team_member(:'team') and not public.is_team_leader(:'team'), 'B bisa bergabung lagi sebagai anggota');

-- ------------------------------------------------------------------
-- Undangan tamu sekali pakai; E (ketua baru) mengundang F lagi
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userF', false) as _ \gset
set role authenticated;
select tes.check((select count(*) from public.cards) = 0, 'tamu yang dicabut tidak melihat card lagi');
select tes.expect_error(format('select public.accept_invite(%L)', :'guest_token'), 'P0002',
  'token tamu lama tidak bisa dipakai lagi');

reset role; select set_config('request.jwt.claim.sub', :'userE', false) as _ \gset
set role authenticated;
insert into public.invites (team_id, card_id, kind) values (:'team', :'card1', 'tamu')
  returning token as guest_token2 \gset

reset role; select set_config('request.jwt.claim.sub', :'userF', false) as _ \gset
set role authenticated;
select public.accept_invite(:'guest_token2') as _ \gset
select tes.check(public.is_card_guest(:'card1'), 'F kembali menjadi tamu lewat undangan baru');

-- ------------------------------------------------------------------
-- Ajakan ketemu
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
insert into public.meeting_polls (team_id, title) values (:'team', 'Rapat revisi') returning id as poll \gset
insert into public.meeting_poll_options (poll_id, team_id, starts_at) values (:'poll', :'team', now() + interval '1 day')
  returning id as opt \gset
insert into public.meeting_poll_votes (poll_id, option_id, team_id, user_id) values (:'poll', :'opt', :'team', :'userB');
select tes.expect_error(format(
  'insert into public.meeting_poll_votes (poll_id, option_id, team_id, user_id) values (%L, %L, %L, %L)',
  :'poll', :'opt', :'team', :'userB'), '23505', 'satu orang satu suara per pilihan');

reset role; select set_config('request.jwt.claim.sub', :'userD', false) as _ \gset
set role authenticated;
select tes.check((select count(*) from public.meeting_polls) = 0, 'orang luar tidak melihat ajakan ketemu');

-- ------------------------------------------------------------------
-- Minta review pembimbing, token push, pembersihan tempat sampah
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
update public.tasks set review_requested_at = now(), review_requested_by = :'userE' where id = :'task2';
select tes.check((select review_requested_by = :'userB' from public.tasks where id = :'task2'),
  'peminta review dicatat dari sesi login, bukan dari isian app');
update public.tasks set review_requested_by = :'userE' where id = :'task2';
select tes.check((select review_requested_by = :'userB' from public.tasks where id = :'task2'),
  'peminta review tidak bisa ditimpa tanpa permintaan baru');
update public.tasks set review_requested_at = null where id = :'task2';
select tes.check((select review_requested_by is null from public.tasks where id = :'task2'),
  'membatalkan review mengosongkan peminta');

select public.register_device_token('tokenperangkat-0123456789-abcdef') as _ \gset
select tes.check((select count(*) from public.device_tokens) = 1, 'token push tersimpan untuk akun yang login');
select tes.expect_error('select public.register_device_token(''pendek'')', '22023', 'token push tidak valid ditolak');

reset role; select set_config('request.jwt.claim.sub', :'userE', false) as _ \gset
set role authenticated;
select public.register_device_token('tokenperangkat-0123456789-abcdef') as _ \gset
select tes.check((select count(*) from public.device_tokens where user_id = :'userE') = 1,
  'HP yang sama dipakai akun lain: token pindah ke akun itu');

reset role; select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
select tes.check((select count(*) from public.device_tokens) = 0, 'token push milik akun lain tidak terlihat');
select tes.expect_error('select public.purge_deleted_cards()', '42501',
  'pembersihan tempat sampah tidak bisa dipanggil dari app');

-- ------------------------------------------------------------------
-- Template tim dan data laporan
-- ------------------------------------------------------------------
select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
insert into public.team_templates (id, team_id, name, kind, data) values
  ('7e000000-0000-4000-8000-000000000001', :'team', 'LKTI tahunan', 'karya_tulis', '{"tahapan":[]}');
select tes.check((select created_by = :'userB' from public.team_templates where id = '7e000000-0000-4000-8000-000000000001'),
  'pembuat template tercatat otomatis');
update public.cards set budget_table = '[{"item":"Tiket","jumlah":3,"harga":150000}]', report_meta = '{"tingkat":"nasional"}'
  where id = :'card1';
select tes.check((select budget_table is not null from public.cards where id = :'card1'), 'anggota bisa mengisi RAB lomba');
reset role;

select set_config('request.jwt.claim.sub', :'userD', false) as _ \gset
set role authenticated;
select tes.check((select count(*) from public.team_templates where team_id = :'team') = 0, 'orang luar tim tidak melihat template tim');
select tes.expect_error(format('insert into public.team_templates (team_id, name, data) values (%L, %L, %L)', :'team', 'Curang', '{}'),
  '42501', 'orang luar tidak bisa membuat template tim');
reset role;

select set_config('request.jwt.claim.sub', :'userC', false) as _ \gset
set role authenticated;
delete from public.team_templates where id = '7e000000-0000-4000-8000-000000000001';
reset role;
select tes.check((select count(*) from public.team_templates where id = '7e000000-0000-4000-8000-000000000001') = 1,
  'pembimbing tidak bisa menghapus template tim');

select set_config('request.jwt.claim.sub', :'userE', false) as _ \gset
set role authenticated;
delete from public.team_templates where id = '7e000000-0000-4000-8000-000000000001';
reset role;
select tes.check((select count(*) from public.team_templates where id = '7e000000-0000-4000-8000-000000000001') = 0,
  'ketua bisa menghapus template');

-- ------------------------------------------------------------------
-- Periode tahap, foto profil, bubarkan tim
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
update public.card_stages set starts_at = now() - interval '3 days' where id = :'stage1';
select tes.check((select starts_at is not null from public.card_stages where id = :'stage1'), 'anggota bisa mengatur tanggal mulai tahap');

update public.profiles set avatar_preset = 'semi:lime' where id = :'userB';
select tes.check((select avatar_preset = 'semi:lime' from public.profiles where id = :'userB'), 'foto profil karakter tersimpan');
select tes.expect_error(format('update public.profiles set avatar_preset = %L where id = %L', 'bukan format', :'userB'), '23514',
  'kode karakter foto profil yang aneh ditolak');
select tes.expect_error(format('update public.profiles set avatar_data = repeat(%L, 90001) where id = %L', 'a', :'userB'), '23514',
  'foto profil terlalu besar ditolak');
update public.profiles set avatar_preset = 'koko:blue' where id = :'userA';
reset role;
select tes.check((select avatar_preset is null from public.profiles where id = :'userA'), 'foto profil orang lain tidak bisa diubah');

select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
select tes.expect_error(format('select public.disband_team(%L, %L)', :'team', 'Tim Hihu'), '42501',
  'anggota biasa tidak bisa membubarkan tim');

-- D membuat tim sendiri lalu membubarkannya.
reset role; select set_config('request.jwt.claim.sub', :'userD', false) as _ \gset
set role authenticated;
select public.create_team('Tim Sementara') as team_tmp \gset
reset role;
insert into public.cards (id, team_id, title) values
  ('c9000000-0000-4000-8000-000000000009', :'team_tmp', 'Lomba sementara');
insert into public.card_stages (card_id, team_id, title, due_at) values
  ('c9000000-0000-4000-8000-000000000009', :'team_tmp', 'Pendaftaran', now() + interval '3 days');
insert into public.tasks (card_id, team_id, title, created_by) values
  ('c9000000-0000-4000-8000-000000000009', :'team_tmp', 'Isi formulir', :'userD');
insert into public.files (card_id, team_id, title, kind, storage_path) values
  ('c9000000-0000-4000-8000-000000000009', :'team_tmp', 'Poster', 'upload', 'tmp/poster.png');
select set_config('request.jwt.claim.sub', :'userD', false) as _ \gset
set role authenticated;
select tes.expect_error(format('select public.disband_team(%L, %L)', :'team_tmp', 'Tim Lain'), '22023',
  'membubarkan tim butuh nama tim yang benar');
select public.disband_team(:'team_tmp', 'tim sementara') as _ \gset
reset role;
select tes.check((select count(*) from public.teams where id = :'team_tmp') = 0, 'ketua bisa membubarkan tim');
select tes.check((select count(*) from public.cards where team_id = :'team_tmp') = 0, 'lomba tim yang dibubarkan ikut terhapus');
select tes.check((select count(*) from public.tasks where team_id = :'team_tmp') = 0, 'tugas tim yang dibubarkan ikut terhapus');
select tes.check((select count(*) from public.storage_cleanup where path = 'tmp/poster.png') = 1,
  'berkas tim yang dibubarkan masuk antrean pembersihan');

-- ------------------------------------------------------------------
-- Folder berkas, mention, hapus akun
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
insert into public.file_folders (card_id, team_id, name) values (:'card1', :'team', 'Deliverable') returning id as folder1 \gset
insert into public.file_folders (card_id, team_id, parent_id, name) values (:'card1', :'team', :'folder1', 'Draf') returning id as folder2 \gset
select tes.expect_error(format('update public.file_folders set parent_id = %L where id = %L', :'folder2', :'folder1'),
  '23514', 'folder tidak bisa dipindah ke dalam subfoldernya sendiri');
insert into public.files (card_id, team_id, folder_id, title, kind, url) values (:'card1', :'team', :'folder2', 'Draf bab 1', 'link', 'https://contoh.id/draf');
select tes.check((select count(*) from public.files where folder_id = :'folder2') = 1, 'berkas bisa masuk subfolder');
insert into public.notes (card_id, team_id, kind, body, mentions) values (:'card1', :'team', 'catatan', 'Tolong cek @Eka', format('["%s"]', :'userE'))
  returning id as note_mention \gset
select tes.expect_error(format('update public.notes set mentions = null where id = %L', :'note_mention'), '23514',
  'daftar sebutan catatan tidak bisa diedit');

reset role; select set_config('request.jwt.claim.sub', :'userC', false) as _ \gset
set role authenticated;
select tes.check((select count(*) from public.file_folders where card_id = :'card1') >= 2, 'pembimbing melihat folder lomba bimbingannya');
select tes.expect_error(format('insert into public.file_folders (card_id, team_id, name) values (%L, %L, %L)', :'card1', :'team', 'X'),
  '42501', 'pembimbing tidak bisa membuat folder');

reset role; select set_config('request.jwt.claim.sub', :'userD', false) as _ \gset
set role authenticated;
select tes.check((select count(*) from public.file_folders) = 0, 'orang luar tidak melihat folder');
select tes.expect_error('select count(*) from public.storage_cleanup', '42501', 'antrean pembersihan tidak terbuka untuk app');

reset role;
delete from public.files where title = 'Draf bab 1';
insert into public.files (card_id, team_id, title, kind, storage_path) values (:'card1', :'team', 'Foto', 'upload', 'x/y/foto.jpg');
delete from public.files where storage_path = 'x/y/foto.jpg';
select tes.check((select count(*) from public.storage_cleanup where path = 'x/y/foto.jpg') = 1, 'berkas unggahan yang terhapus masuk antrean pembersihan');

-- F (tamu) menghapus akunnya: keluar dari semua akses, nama dianonimkan.
reset role; select set_config('request.jwt.claim.sub', :'userF', false) as _ \gset
set role authenticated;
select public.delete_my_account() as _ \gset
reset role;
select tes.check((select display_name from public.profiles where id = :'userF') = 'Pengguna terhapus', 'hapus akun menganonimkan nama');
select tes.check((select count(*) from public.card_access where user_id = :'userF') = 0, 'hapus akun mencabut akses lomba');

-- E (ketua satu-satunya, tim masih punya anggota) tidak bisa langsung menghapus akun.
select set_config('request.jwt.claim.sub', :'userE', false) as _ \gset
set role authenticated;
select tes.expect_error('select public.delete_my_account()', '23514', 'ketua terakhir harus menunjuk ketua lain dulu');

-- ------------------------------------------------------------------
-- Tahapan (goal, kriteria, tahap aktif), thumbnail, kop tim
-- ------------------------------------------------------------------
reset role;
insert into public.cards (team_id, title, kind) values (:'team', 'Lomba Lain', 'lainnya') returning id as card_x \gset
insert into public.card_stages (card_id, team_id, title, position) values (:'card_x', :'team', 'Final', 0) returning id as stage_x \gset

select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
update public.card_stages set goal = 'Abstrak lolos 50 besar', criteria_table = '[["Kriteria","Bobot"],["Orisinalitas","40%"]]' where id = :'stage1';
select tes.check((select goal from public.card_stages where id = :'stage1') = 'Abstrak lolos 50 besar', 'anggota bisa mengisi goal tahap');
update public.cards set current_stage_id = :'stage1' where id = :'card1';
select tes.check((select current_stage_id from public.cards where id = :'card1') = :'stage1'::uuid, 'anggota bisa memilih tahap aktif');
select tes.expect_error(format('update public.cards set current_stage_id = %L where id = %L', :'stage_x', :'card1'), '23514',
  'tahap aktif dari lomba lain ditolak');
select tes.expect_error(format('update public.files set thumb_data = repeat(%L, 24001) where card_id = %L', 'a', :'card1'), '23514',
  'thumbnail berkas dibatasi ukurannya');
update public.teams set institution_name = 'Universitas Contoh' where id = :'team';
select tes.check((select institution_name from public.teams where id = :'team') is null, 'anggota biasa tidak bisa mengubah kop tim');

reset role; select set_config('request.jwt.claim.sub', :'userE', false) as _ \gset
set role authenticated;
update public.teams set institution_name = 'Universitas Contoh', report_signers = '[{"jabatan":"Ketua Tim","nama":"Eka","nomor":"","kelompok":"pengusul"}]'
  where id = :'team';
select tes.check((select institution_name from public.teams where id = :'team') = 'Universitas Contoh', 'ketua bisa mengisi kop tim');

reset role;
delete from public.card_stages where id = :'stage1';
select tes.check((select current_stage_id from public.cards where id = :'card1') is null, 'tahap aktif kembali otomatis kalau tahapnya dihapus');
delete from public.cards where id = :'card_x';

reset role;
\echo 'SEMUA TES LULUS'
