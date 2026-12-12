-- =====================================================================
-- Gelombang 12 Des (pagi)
--   * template lomba milik tim (disimpan dari lomba yang sudah ada)
--   * rencana anggaran (RAB) dan data laporan per lomba untuk ekspor PDF
--     (LPJ/SKPI dan proposal permohonan bantuan dana)
-- =====================================================================

-- ---------------------------------------------------------------------
-- Template tim
-- ---------------------------------------------------------------------
-- data: JSON struktur lomba (kategori, tahapan, tugas, persyaratan, tabel
-- objektif) tanpa tanggal, orang, catatan, atau berkas.
create table public.team_templates (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references public.teams (id) on delete cascade,
  name text not null check (char_length(btrim(name)) between 1 and 80),
  kind text not null default 'lainnya' check (char_length(kind) <= 40),
  data text not null check (char_length(data) <= 60000),
  created_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index team_templates_team on public.team_templates (team_id);

create or replace function public.enforce_template_rules()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.created_by := coalesce(auth.uid(), new.created_by);
  elsif new.team_id is distinct from old.team_id then
    raise exception 'Template tidak bisa dipindah ke tim lain' using errcode = '23514';
  end if;
  return new;
end;
$$;

create trigger enforce_template_rules before insert or update on public.team_templates
  for each row execute function public.enforce_template_rules();
create trigger touch_updated_at before update on public.team_templates
  for each row execute function public.touch_updated_at();

alter table public.team_templates enable row level security;
create policy team_templates_select on public.team_templates for select to authenticated
  using (public.is_team_member(team_id));
create policy team_templates_insert on public.team_templates for insert to authenticated
  with check (public.is_team_member(team_id));
create policy team_templates_update on public.team_templates for update to authenticated
  using (public.is_team_member(team_id)) with check (public.is_team_member(team_id));
-- Hapus: pembuatnya atau ketua.
create policy team_templates_delete on public.team_templates for delete to authenticated
  using (public.is_team_member(team_id)
         and (created_by = (select auth.uid()) or public.is_team_leader(team_id)));
revoke all on public.team_templates from anon;
grant select, insert, update, delete on public.team_templates to authenticated;
grant all on public.team_templates to service_role;

alter publication powersync add table public.team_templates;

-- ---------------------------------------------------------------------
-- RAB dan data laporan
-- ---------------------------------------------------------------------
-- budget_table: JSON [{"item","jumlah","satuan","harga"}]
-- report_meta : JSON {"tingkat","kampus","kepada","lokasi","nim":{user_id: nim}}
alter table public.cards
  add column budget_table text check (budget_table is null or char_length(budget_table) <= 12000),
  add column report_meta text check (report_meta is null or char_length(report_meta) <= 6000);
