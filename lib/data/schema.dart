import 'package:powersync/powersync.dart';

/// Skema database lokal di HP. Harus sejalan dengan tabel di
/// supabase/migrations dan aturan sinkron di powersync/sync-config.yaml.
///
/// Kolom `id` dibuat otomatis oleh PowerSync. Boolean disimpan sebagai
/// integer (0/1), waktu sebagai teks ISO 8601.
final schema = Schema([
  Table('profiles', [
    Column.text('display_name'),
    Column.text('avatar_url'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ]),
  Table('teams', [
    Column.text('name'),
    Column.text('join_code'),
    Column.text('created_by'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ]),
  Table('team_members', [
    Column.text('team_id'),
    Column.text('user_id'),
    Column.text('role'),
    Column.text('status'),
    Column.text('joined_at'),
    Column.text('left_at'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index.ascending('team_members_user', ['user_id']),
    Index.ascending('team_members_team', ['team_id']),
  ]),
  Table('invites', [
    Column.text('team_id'),
    Column.text('card_id'),
    Column.text('kind'),
    Column.text('token'),
    Column.text('created_by'),
    Column.text('expires_at'),
    Column.text('revoked_at'),
    Column.integer('used_count'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ]),
  Table('cards', [
    Column.text('team_id'),
    Column.text('title'),
    Column.text('organizer'),
    Column.text('guidebook_url'),
    Column.text('kind'),
    Column.text('status'),
    Column.text('result'),
    Column.integer('result_rank'),
    Column.text('target'),
    Column.text('criteria'),
    Column.text('main_idea'),
    Column.text('archived_at'),
    Column.text('deleted_at'),
    Column.text('created_by'),
    Column.text('updated_by'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index.ascending('cards_team', ['team_id']),
  ]),
  Table('card_pins', [
    Column.text('user_id'),
    Column.text('card_id'),
    Column.text('team_id'),
    Column.text('created_at'),
  ]),
  Table('card_participants', [
    Column.text('card_id'),
    Column.text('team_id'),
    Column.text('user_id'),
    Column.text('created_at'),
  ]),
  // Akses khusus satu card: role 'pembimbing' (lihat + komentar) atau 'tamu'
  // (anggota khusus lomba ini, bisa menulis di card ini saja).
  Table('card_access', [
    Column.text('card_id'),
    Column.text('team_id'),
    Column.text('user_id'),
    Column.text('role'),
    Column.text('added_by'),
    Column.text('created_at'),
  ], indexes: [
    Index.ascending('card_access_user', ['user_id']),
  ]),
  Table('card_stages', [
    Column.text('card_id'),
    Column.text('team_id'),
    Column.text('title'),
    Column.text('due_at'),
    Column.integer('position'),
    Column.text('outcome'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index.ascending('card_stages_card', ['card_id']),
  ]),
  Table('task_categories', [
    Column.text('card_id'),
    Column.text('team_id'),
    Column.text('name'),
    Column.integer('position'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index.ascending('task_categories_card', ['card_id']),
  ]),
  Table('tasks', [
    Column.text('card_id'),
    Column.text('team_id'),
    Column.text('category_id'),
    Column.text('stage_id'),
    Column.text('title'),
    Column.text('description'),
    Column.text('assignee_id'),
    Column.text('due_at'),
    Column.text('done_at'),
    Column.text('done_by'),
    Column.integer('requires_attachment'),
    Column.text('review_requested_at'),
    Column.text('review_requested_by'),
    Column.text('created_by'),
    Column.text('updated_by'),
    Column.text('deleted_at'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index.ascending('tasks_card', ['card_id']),
    Index.ascending('tasks_assignee', ['assignee_id']),
  ]),
  Table('notes', [
    Column.text('card_id'),
    Column.text('team_id'),
    Column.text('task_id'),
    Column.text('kind'),
    Column.text('body'),
    Column.text('pinned_at'),
    Column.text('author_id'),
    Column.text('deleted_at'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index.ascending('notes_card', ['card_id']),
  ]),
  Table('files', [
    Column.text('card_id'),
    Column.text('team_id'),
    Column.text('task_id'),
    Column.text('category'),
    Column.text('title'),
    Column.text('kind'),
    Column.text('url'),
    Column.text('storage_path'),
    Column.integer('size_bytes'),
    Column.text('mime_type'),
    Column.text('uploaded_by'),
    Column.text('deleted_at'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index.ascending('files_card', ['card_id']),
  ]),
  Table('meeting_polls', [
    Column.text('team_id'),
    Column.text('card_id'),
    Column.text('title'),
    Column.text('closes_at'),
    Column.text('decided_option_id'),
    Column.text('created_by'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ]),
  Table('meeting_poll_options', [
    Column.text('poll_id'),
    Column.text('team_id'),
    Column.text('starts_at'),
    Column.text('ends_at'),
    Column.text('created_at'),
  ]),
  Table('meeting_poll_votes', [
    Column.text('poll_id'),
    Column.text('option_id'),
    Column.text('team_id'),
    Column.text('user_id'),
    Column.text('created_at'),
  ]),
  // Hanya di HP: perubahan yang ditolak server, supaya pengguna diberi tahu
  // alih-alih perubahannya hilang diam-diam.
  Table.localOnly('rejected_changes', [
    Column.text('table_name'),
    Column.text('row_id'),
    Column.text('operation'),
    Column.text('message'),
    Column.text('created_at'),
  ]),
  // Pengaturan di HP ini saja (tema, pengingat). id = nama pengaturan.
  Table.localOnly('app_settings', [
    Column.text('value'),
  ]),
  // Berkas yang disimpan offline di HP ini. id = id baris files.
  Table.localOnly('offline_files', [
    Column.text('card_id'),
    Column.text('local_path'),
    Column.integer('size_bytes'),
    Column.text('saved_at'),
  ]),
]);
