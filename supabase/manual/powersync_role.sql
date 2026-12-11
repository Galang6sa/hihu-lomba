-- Jalankan SEKALI di SQL Editor Supabase (bukan lewat migration),
-- setelah mengganti GANTI_DENGAN_PASSWORD_KUAT. Jangan commit password asli.
--
-- Role ini dipakai PowerSync untuk membaca perubahan data (replikasi).
-- Ia melewati RLS, karena yang menentukan siapa menerima data apa adalah
-- aturan sinkron di powersync/sync-config.yaml. Aturan itu HARUS sejalan
-- dengan RLS di migration (keduanya membaca team_members dan card_advisors).

create role powersync_role with replication bypassrls login password 'GANTI_DENGAN_PASSWORD_KUAT';

grant usage on schema public to powersync_role;
grant select on all tables in schema public to powersync_role;
alter default privileges in schema public grant select on tables to powersync_role;
