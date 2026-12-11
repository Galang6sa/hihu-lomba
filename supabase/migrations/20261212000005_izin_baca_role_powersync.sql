-- =====================================================================
-- Integrasi Supabase di dashboard PowerSync bisa membuat role sendiri
-- (mis. powersync_5b35...), bukan powersync_role dari folder manual.
-- Semua role berawalan "powersync" diberi izin baca untuk tabel yang ada dan
-- tabel yang dibuat migration berikutnya, supaya tabel baru tidak lagi gagal
-- divalidasi dengan "permission denied".
-- =====================================================================
do $$
declare
  r record;
begin
  for r in select rolname from pg_roles where rolname like 'powersync%' loop
    execute format('grant usage on schema public to %I', r.rolname);
    execute format('grant select on all tables in schema public to %I', r.rolname);
    execute format('alter default privileges in schema public grant select on tables to %I', r.rolname);
  end loop;
end;
$$;
