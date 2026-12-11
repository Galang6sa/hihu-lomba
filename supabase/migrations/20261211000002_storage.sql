-- =====================================================================
-- Penyimpanan file (Supabase Storage)
--
-- Bucket privat "card-files". Jalur file wajib berbentuk:
--   <team_id>/<card_id>/<nama-file>
-- sehingga izin bisa diturunkan dari jalur yang sama dengan RLS tabel.
-- Batas 20 MB per file supaya kuota gratis 1 GB tidak cepat habis;
-- file besar sebaiknya disimpan sebagai link (mis. Google Drive).
-- =====================================================================

insert into storage.buckets (id, name, public, file_size_limit)
values ('card-files', 'card-files', false, 20971520)
on conflict (id) do nothing;

-- Mengurai jalur dengan aman: jalur yang tidak valid menghasilkan null, bukan error.
create or replace function public.storage_path_ids(p_name text, out team_id uuid, out card_id uuid)
language plpgsql
immutable
set search_path = ''
as $$
declare
  parts text[] := string_to_array(p_name, '/');
begin
  if array_length(parts, 1) < 3 then
    return;
  end if;
  begin
    team_id := parts[1]::uuid;
    card_id := parts[2]::uuid;
  exception when invalid_text_representation then
    team_id := null;
    card_id := null;
  end;
end;
$$;

create or replace function public.can_read_storage_path(p_name text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((
    select public.can_view_card(ids.card_id, ids.team_id)
           and exists (select 1 from public.cards c where c.id = ids.card_id and c.team_id = ids.team_id)
    from public.storage_path_ids(p_name) ids
    where ids.team_id is not null
  ), false);
$$;

create or replace function public.can_write_storage_path(p_name text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((
    select public.can_write_card(ids.card_id, ids.team_id)
           and exists (
             select 1 from public.cards c
             where c.id = ids.card_id and c.team_id = ids.team_id
               and c.archived_at is null and c.deleted_at is null
           )
    from public.storage_path_ids(p_name) ids
    where ids.team_id is not null
  ), false);
$$;

revoke execute on function
  public.storage_path_ids(text),
  public.can_read_storage_path(text),
  public.can_write_storage_path(text)
  from public, anon, authenticated;

grant execute on function
  public.storage_path_ids(text),
  public.can_read_storage_path(text),
  public.can_write_storage_path(text)
  to authenticated;

create policy card_files_select on storage.objects for select to authenticated
  using (bucket_id = 'card-files' and public.can_read_storage_path(name));

create policy card_files_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'card-files' and public.can_write_storage_path(name));

create policy card_files_update on storage.objects for update to authenticated
  using (bucket_id = 'card-files' and public.can_write_storage_path(name))
  with check (bucket_id = 'card-files' and public.can_write_storage_path(name));

create policy card_files_delete on storage.objects for delete to authenticated
  using (bucket_id = 'card-files' and public.can_write_storage_path(name));
