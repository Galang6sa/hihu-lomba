-- =====================================================================
-- Revisi 12 Des (sore)
--   * tahapan lomba punya goal, kriteria penilaian, dan berkas wajib
--     sendiri; tahap aktif bisa dipilih manual
--   * thumbnail kecil untuk berkas gambar (tampilan ala Drive)
--   * kop surat dan penanda tangan bawaan tim untuk ekspor PDF
-- Semua tambahan berupa kolom, jadi aturan sinkron PowerSync tidak berubah
-- (setiap tabel sudah disinkronkan dengan SELECT *).
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tahapan
-- ---------------------------------------------------------------------
-- goal          : target tim untuk tahap ini (teks bebas)
-- criteria_table: JSON sama seperti cards.criteria_table, khusus tahap ini
alter table public.card_stages
  add column goal text check (goal is null or char_length(goal) <= 600),
  add column criteria_table text check (criteria_table is null or char_length(criteria_table) <= 8000);

-- Tahap aktif pilihan manual. Kosong = dipilih otomatis dari tanggal.
alter table public.cards
  add column current_stage_id uuid references public.card_stages (id) on delete set null;

-- Tahap aktif harus milik lomba yang sama.
create or replace function public.check_current_stage()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.current_stage_id is not null and not exists (
    select 1 from public.card_stages s where s.id = new.current_stage_id and s.card_id = new.id
  ) then
    raise exception 'Tahap aktif harus tahap dari lomba ini' using errcode = '23514';
  end if;
  return new;
end;
$$;

create trigger check_current_stage before insert or update of current_stage_id on public.cards
  for each row execute function public.check_current_stage();

-- ---------------------------------------------------------------------
-- Thumbnail berkas
-- ---------------------------------------------------------------------
-- JPEG kecil (sisi terpanjang 240 px) dalam base64, dibuat HP pengunggah.
alter table public.files
  add column thumb_data text check (thumb_data is null or char_length(thumb_data) <= 24000);

-- ---------------------------------------------------------------------
-- Kop surat dan penanda tangan bawaan tim
-- ---------------------------------------------------------------------
-- report_signers: JSON [{"jabatan","nama","nomor","kelompok"}]
--   kelompok: "pengusul" | "mengetahui" | "menyetujui"
alter table public.teams
  add column institution_name text check (institution_name is null or char_length(institution_name) <= 160),
  add column institution_logo text check (institution_logo is null or char_length(institution_logo) <= 120000),
  add column report_signers text check (report_signers is null or char_length(report_signers) <= 6000);

-- Data laporan per lomba sekarang ikut menyimpan layout dan penanda tangan.
alter table public.cards drop constraint if exists cards_report_meta_check;
alter table public.cards
  add constraint cards_report_meta_check check (report_meta is null or char_length(report_meta) <= 12000);
