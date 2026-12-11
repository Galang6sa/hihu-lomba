-- =====================================================================
-- Publication untuk PowerSync (nama wajib "powersync").
-- Hanya tabel yang ikut sinkron ke HP. device_tokens sengaja tidak ikut.
--
-- Role database untuk PowerSync berisi password, jadi TIDAK ditaruh di
-- migration ini. Jalankan supabase/manual/powersync_role.sql secara manual
-- di SQL Editor Supabase setelah mengganti password-nya.
-- =====================================================================

create publication powersync for table
  public.profiles,
  public.teams,
  public.team_members,
  public.invites,
  public.cards,
  public.card_pins,
  public.card_participants,
  public.card_access,
  public.card_stages,
  public.task_categories,
  public.tasks,
  public.notes,
  public.files,
  public.meeting_polls,
  public.meeting_poll_options,
  public.meeting_poll_votes;
