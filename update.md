# Izin baca PowerSync untuk tabel baru

Dibuat dari commit HEAD~1 sampai a3f31e4. Upload file ini ke akar repo; workflow
"Terapkan update.md" menerapkannya, menggambar ulang maskot, lalu menjalankan build.

### `supabase/migrations/20261212000004_izin_baca_powersync.sql`
```sql
-- =====================================================================
-- PowerSync membaca tabel lewat role powersync_role (dibuat manual dari
-- supabase/manual/powersync_role.sql). Izin bawaan di file itu hanya berlaku
-- untuk tabel yang dibuat oleh role yang menjalankannya, sedangkan migration
-- dijalankan CLI dengan role lain, sehingga tabel baru (mis. file_folders)
-- tidak terbaca ("permission denied"). Migration ini memberi izin baca untuk
-- tabel yang sudah ada dan tabel yang dibuat migration berikutnya.
-- =====================================================================
do $$
begin
  if exists (select 1 from pg_roles where rolname = 'powersync_role') then
    execute 'grant usage on schema public to powersync_role';
    execute 'grant select on all tables in schema public to powersync_role';
    execute 'alter default privileges in schema public grant select on tables to powersync_role';
  else
    raise notice 'powersync_role belum ada; jalankan supabase/manual/powersync_role.sql dulu';
  end if;
end;
$$;
```
