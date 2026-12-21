import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/guidebook_import.dart';
import '../domain/labels.dart';
import '../domain/report.dart';
import '../domain/schedule.dart';
import '../domain/templates.dart';
import '../domain/text_clean.dart';
import 'backend.dart';

part 'repo_extra.dart';

/// Semua akses data lewat file ini, bukan langsung dari layar.
/// Kalau nanti cara sinkron berubah, cukup file ini yang disesuaikan.
///
/// Dua jenis aksi:
///  * Lewat database lokal (db.*): jalan offline, otomatis terkirim saat online.
///  * Lewat Supabase langsung (supabase.*): wajib online, mis. membuat tim,
///    bergabung, keluar, dan membuat undangan. Error-nya ditampilkan ke pengguna.

typedef Rows = List<Map<String, dynamic>>;

Stream<Rows> _watch(String sql, [List<Object?> params = const []]) => db
    .watch(sql, parameters: params)
    .map((rows) => rows.map((r) => Map<String, dynamic>.of(r)).toList());

/// Ringkasan card untuk daftar: peranku, progres tugas, dan tahap berikutnya.
/// ?1 = id pengguna. Kondisi tambahan di [where] boleh memakai ?2.
String _cardSummarySql(String where) => '''
  SELECT c.id, c.team_id, c.title, c.kind, c.status, c.result, c.result_rank, c.archived_at, c.updated_at,
         t.name AS team_name,
         CASE WHEN EXISTS (SELECT 1 FROM team_members m
                           WHERE m.team_id = c.team_id AND m.user_id = ?1 AND m.status = 'aktif') THEN 'anggota'
              ELSE (SELECT a.role FROM card_access a WHERE a.card_id = c.id AND a.user_id = ?1)
         END AS my_role,
         (SELECT COUNT(*) FROM tasks x WHERE x.card_id = c.id AND x.deleted_at IS NULL) AS task_total,
         (SELECT COUNT(*) FROM tasks x
           WHERE x.card_id = c.id AND x.deleted_at IS NULL AND x.done_at IS NOT NULL) AS task_done,
         (SELECT s.title FROM card_stages s WHERE s.card_id = c.id AND s.outcome IS NULL
           ORDER BY s.position, s.due_at LIMIT 1) AS next_stage,
         (SELECT s.due_at FROM card_stages s WHERE s.card_id = c.id AND s.outcome IS NULL
           ORDER BY s.position, s.due_at LIMIT 1) AS next_due,
         EXISTS (SELECT 1 FROM card_pins p WHERE p.card_id = c.id AND p.user_id = ?1) AS pinned,
         EXISTS (SELECT 1 FROM team_members m WHERE m.team_id = c.team_id AND m.user_id = ?1
                   AND m.status = 'aktif' AND m.role = 'ketua') AS i_lead
  FROM cards c
  LEFT JOIN teams t ON t.id = c.team_id
  WHERE c.deleted_at IS NULL AND ($where)
  ORDER BY c.archived_at IS NOT NULL, c.updated_at DESC
''';

String _requireUser() {
  final id = currentUserId;
  if (id == null) throw StateError('Belum login');
  return id;
}

// ---------------------------------------------------------------------------
// Tim
// ---------------------------------------------------------------------------

class TeamRepository {
  Stream<Rows> watchMyTeams() => _watch('''
    SELECT t.id, t.name, t.join_code, t.logo_data, m.role
    FROM teams t
    JOIN team_members m ON m.team_id = t.id
    WHERE m.user_id = ? AND m.status = 'aktif'
    ORDER BY t.name COLLATE NOCASE
  ''', [currentUserId]);

  /// Tim milikku beserta jumlah lomba aktif, prestasi, dan nama anggota.
  Stream<Rows> watchMyTeamsSummary() => _watch('''
    SELECT t.id, t.name, t.join_code, t.logo_data, m.role,
           (SELECT COUNT(*) FROM cards c
             WHERE c.team_id = t.id AND c.deleted_at IS NULL AND c.archived_at IS NULL
               AND c.status != 'selesai') AS active_cards,
           (SELECT COUNT(*) FROM cards c
             WHERE c.team_id = t.id AND c.deleted_at IS NULL AND c.result IN ('juara', 'finalis')) AS achievements,
           (SELECT group_concat(COALESCE(p.display_name, '?'), '|')
              FROM team_members x LEFT JOIN profiles p ON p.id = x.user_id
             WHERE x.team_id = t.id AND x.status = 'aktif') AS member_names
    FROM teams t
    JOIN team_members m ON m.team_id = t.id
    WHERE m.user_id = ? AND m.status = 'aktif'
    ORDER BY t.name COLLATE NOCASE
  ''', [currentUserId]);

  Stream<Rows> watchTeam(String teamId) => _watch(
      'SELECT id, name, join_code FROM teams WHERE id = ?', [teamId]);

  Stream<Rows> watchMembers(String teamId) => _watch('''
    SELECT m.user_id, m.role, m.status, p.display_name
    FROM team_members m
    LEFT JOIN profiles p ON p.id = m.user_id
    WHERE m.team_id = ?
    ORDER BY m.status, m.role DESC, p.display_name COLLATE NOCASE
  ''', [teamId]);

  Stream<String?> watchMyRole(String teamId) => _watch(
        "SELECT role FROM team_members WHERE team_id = ? AND user_id = ? AND status = 'aktif'",
        [teamId, currentUserId],
      ).map((rows) => rows.isEmpty ? null : rows.first['role'] as String?);

  // --- wajib online ---

  Future<String> createTeam(String name) async =>
      await supabase.rpc('create_team', params: {'p_name': name.trim()}) as String;

  Future<String> joinByCode(String code) async =>
      await supabase.rpc('join_team_by_code', params: {'p_code': normalizeJoinCode(code)}) as String;

  Future<void> acceptInvite(String token) =>
      supabase.rpc('accept_invite', params: {'p_token': normalizeToken(token)});

  /// Satu kolom untuk kode tim (6 karakter) maupun token undangan (panjang),
  /// jadi pengguna tidak perlu tahu bedanya. Mengembalikan id tim jika
  /// bergabung lewat kode; null jika lewat token (data muncul setelah sinkron).
  Future<String?> joinWithCodeOrToken(String input) async {
    final token = normalizeToken(input);
    if (token.length > 12) {
      await acceptInvite(token);
      return null;
    }
    return joinByCode(input);
  }

  Future<void> leaveTeam(String teamId) =>
      supabase.rpc('leave_team', params: {'p_team_id': teamId});

  Future<void> removeMember(String teamId, String userId) => supabase
      .rpc('remove_member', params: {'p_team_id': teamId, 'p_user_id': userId});

  Future<void> setMemberRole(String teamId, String userId, String role) =>
      supabase.rpc('set_member_role',
          params: {'p_team_id': teamId, 'p_user_id': userId, 'p_role': role});

  Future<String> regenerateJoinCode(String teamId) async =>
      await supabase.rpc('regenerate_join_code', params: {'p_team_id': teamId}) as String;

  /// Membubarkan tim beserta seluruh isinya. Hanya ketua; [confirmName] harus
  /// sama dengan nama tim (dicek juga di server).
  Future<void> disband(String teamId, String confirmName) =>
      supabase.rpc('disband_team', params: {'p_team_id': teamId, 'p_confirm': confirmName.trim()});

  /// Ganti nama tim (ketua). Lewat database lokal, jadi jalan offline.
  Future<void> rename(String teamId, String name) =>
      db.execute('UPDATE teams SET name = ?, updated_at = ? WHERE id = ?', [name.trim(), nowIso(), teamId]);
}

// ---------------------------------------------------------------------------
// Card lomba
// ---------------------------------------------------------------------------

class CardRepository {
  /// Semua card yang ada di HP ini (tim sendiri + card tempat aku tamu/pembimbing).
  Stream<Rows> watchAllCards() => _watch(_cardSummarySql('1 = 1'), [currentUserId]);

  Stream<Rows> watchTeamCards(String teamId) =>
      _watch(_cardSummarySql('c.team_id = ?2'), [currentUserId, teamId]);

  Stream<Map<String, dynamic>?> watchCard(String cardId) => _watch('''
    SELECT c.*, t.name AS team_name, t.logo_data AS team_logo,
           EXISTS (SELECT 1 FROM card_pins p WHERE p.card_id = c.id AND p.user_id = ?) AS pinned
    FROM cards c
    LEFT JOIN teams t ON t.id = c.team_id
    WHERE c.id = ?
  ''', [currentUserId, cardId]).map((rows) => rows.isEmpty ? null : rows.first);

  /// Membuat card beserta kategori, tahapan, persyaratan, dan berkas dari
  /// template jenis lomba. Satu transaksi lokal: semua tersimpan sekaligus,
  /// lalu dikirim berurutan saat online.
  /// Lomba baru dari template bawaan jenisnya, atau dari template tim [custom].
  Future<String> createCard({
    required String teamId,
    required String title,
    required String kind,
    TeamTemplateData? custom,
  }) async {
    final userId = _requireUser();
    final now = nowIso();
    final template = custom?.structure ?? templateFor(kind);
    return db.writeTransaction((tx) async {
      Future<String> newId() async => (await tx.get('SELECT uuid() AS id'))['id'] as String;

      final cardId = await newId();
      await tx.execute('''
        INSERT INTO cards (id, team_id, title, kind, status, created_by, updated_by, created_at, updated_at)
        VALUES (?, ?, ?, ?, 'diincar', ?, ?, ?, ?)
      ''', [cardId, teamId, title.trim(), kind, userId, userId, now, now]);

      final categoryIds = <String, String>{};
      for (var i = 0; i < template.categories.length; i++) {
        final categoryId = await newId();
        categoryIds[template.categories[i]] = categoryId;
        await tx.execute('''
          INSERT INTO task_categories (id, card_id, team_id, name, position, created_at, updated_at)
          VALUES (?, ?, ?, ?, ?, ?, ?)
        ''', [categoryId, cardId, teamId, template.categories[i], i, now, now]);
      }

      for (var i = 0; i < template.stages.length; i++) {
        await tx.execute('''
          INSERT INTO card_stages (id, card_id, team_id, title, position, created_at, updated_at)
          VALUES (uuid(), ?, ?, ?, ?, ?, ?)
        ''', [cardId, teamId, template.stages[i], i, now, now]);
      }

      for (final task in template.tasks) {
        await tx.execute('''
          INSERT INTO tasks (id, card_id, team_id, category_id, title, requires_attachment,
                             created_by, updated_by, created_at, updated_at)
          VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''', [
          cardId, teamId, categoryIds[task.category], task.title, task.attachment ? 1 : 0,
          userId, userId, now, now,
        ]);
      }

      if (custom != null && custom.fields.isNotEmpty) {
        final columns = custom.fields.keys.map((k) => '$k = ?').join(', ');
        await tx.execute('UPDATE cards SET $columns WHERE id = ?', [...custom.fields.values, cardId]);
      }

      // Folder berkas awal (atau struktur folder template tim); bisa diganti
      // nama, ditambah, atau dihapus.
      final paths = (custom?.structure.folders.isNotEmpty ?? false) ? custom!.structure.folders : defaultFolders;
      final folderIds = <String, String>{};
      for (var i = 0; i < paths.length; i++) {
        final parts = paths[i].split('/').map((x) => x.trim()).where((x) => x.isNotEmpty).toList();
        if (parts.isEmpty || parts.length > 12) continue;
        String? parent;
        for (var depth = 0; depth < parts.length; depth++) {
          final key = parts.sublist(0, depth + 1).join('/');
          var id = folderIds[key];
          if (id == null) {
            id = await newId();
            folderIds[key] = id;
            await tx.execute('''
              INSERT INTO file_folders (id, card_id, team_id, parent_id, name, position, created_by, created_at, updated_at)
              VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            ''', [id, cardId, teamId, parent, parts[depth], i, userId, now, now]);
          }
          parent = id;
        }
      }
      return cardId;
    });
  }

  Future<void> updateFields(String cardId, Map<String, Object?> fields) async {
    if (fields.isEmpty) return;
    final columns = fields.keys.map((k) => '$k = ?').join(', ');
    await db.execute(
      'UPDATE cards SET $columns, updated_by = ?, updated_at = ? WHERE id = ?',
      [...fields.values, currentUserId, nowIso(), cardId],
    );
  }

  /// Status "selesai" wajib disertai hasil (aturan yang sama ada di server).
  Future<void> setStatus(String cardId, String status, {String? result, int? rank}) async {
    if (status == 'selesai' && result == null) {
      throw ArgumentError('Lomba yang selesai wajib punya hasil');
    }
    await updateFields(cardId, {
      'status': status,
      'result': status == 'selesai' ? result : null,
      'result_rank': status == 'selesai' && result == 'juara' ? rank : null,
    });
  }

  /// Peranku di card ini: 'anggota' (anggota aktif tim), 'tamu', 'pembimbing', atau null.
  Stream<String?> watchMyRole(String cardId, String teamId) => _watch('''
    SELECT CASE
      WHEN EXISTS (SELECT 1 FROM team_members
                   WHERE team_id = ? AND user_id = ? AND status = 'aktif') THEN 'anggota'
      ELSE (SELECT role FROM card_access WHERE card_id = ? AND user_id = ?)
    END AS role
  ''', [teamId, currentUserId, cardId, currentUserId])
      .map((rows) => rows.isEmpty ? null : rows.first['role'] as String?);

  /// Pembimbing dan tamu card ini.
  Stream<Rows> watchCardPeople(String cardId) => _watch('''
    SELECT a.id, a.user_id, a.role, p.display_name
    FROM card_access a
    LEFT JOIN profiles p ON p.id = a.user_id
    WHERE a.card_id = ?
    ORDER BY a.role, p.display_name COLLATE NOCASE
  ''', [cardId]);

  /// Mencabut akses pembimbing/tamu (tugas tamu yang belum selesai dilepas oleh server).
  Future<void> removeCardAccess(String accessId) =>
      db.execute('DELETE FROM card_access WHERE id = ?', [accessId]);

  /// Undangan pribadi sekali pakai untuk satu card (wajib online).
  /// kind: 'pembimbing' atau 'tamu'. Mengembalikan token untuk dibagikan.
  Future<String> createCardInvite({
    required String teamId,
    required String cardId,
    required String kind,
  }) async {
    final row = await supabase
        .from('invites')
        .insert({'team_id': teamId, 'card_id': cardId, 'kind': kind})
        .select('token')
        .single();
    return row['token'] as String;
  }

  Future<void> setArchived(String cardId, bool archived) =>
      updateFields(cardId, {'archived_at': archived ? nowIso() : null});

  Future<void> rename(String cardId, String title) => updateFields(cardId, {'title': title.trim()});

  /// Apakah lomba ini punya pembimbing (untuk tombol "Minta review").
  Future<bool> hasAdvisor(String cardId) async =>
      (await db.getOptional(
        "SELECT 1 AS x FROM card_access WHERE card_id = ? AND role = 'pembimbing' LIMIT 1",
        [cardId],
      )) !=
      null;

  /// Pindah ke tempat sampah (khusus ketua; server memeriksa hal yang sama).
  /// Dihapus permanen otomatis setelah 30 hari.
  Future<void> moveToTrash(String cardId) => updateFields(cardId, {'deleted_at': nowIso()});

  Future<void> restoreFromTrash(String cardId) => updateFields(cardId, {'deleted_at': null});

  /// Hapus permanen (khusus ketua, hanya dari tempat sampah). Berkas unggahan
  /// dihapus dari Storage lebih dulu, jadi butuh internet.
  Future<void> deletePermanently(String cardId) async {
    final rows = await db.getAll(
      "SELECT storage_path FROM files WHERE card_id = ? AND kind = 'upload' AND storage_path IS NOT NULL",
      [cardId],
    );
    final paths = [for (final r in rows) r['storage_path'] as String];
    if (paths.isNotEmpty) await supabase.storage.from(fileBucket).remove(paths);
    await offlineFiles.removeForCard(cardId);
    await db.execute('DELETE FROM cards WHERE id = ?', [cardId]);
  }

  /// Lomba di tempat sampah milik satu tim.
  Stream<Rows> watchTrash(String teamId) => _watch('''
    SELECT id, title, kind, deleted_at FROM cards
    WHERE team_id = ? AND deleted_at IS NOT NULL
    ORDER BY deleted_at DESC
  ''', [teamId]);

  Future<void> setPinned(String cardId, String teamId, bool pinned) async {
    final userId = _requireUser();
    if (pinned) {
      await db.execute('''
        INSERT INTO card_pins (id, user_id, card_id, team_id, created_at)
        SELECT uuid(), ?, ?, ?, ?
        WHERE NOT EXISTS (SELECT 1 FROM card_pins WHERE user_id = ? AND card_id = ?)
      ''', [userId, cardId, teamId, nowIso(), userId, cardId]);
    } else {
      await db.execute(
          'DELETE FROM card_pins WHERE user_id = ? AND card_id = ?', [userId, cardId]);
    }
  }
}

// ---------------------------------------------------------------------------
// Tahapan, kategori, dan to-do
// ---------------------------------------------------------------------------

class TaskRepository {
  Stream<Rows> watchStages(String cardId) => _watch('''
    SELECT * FROM card_stages WHERE card_id = ?
    ORDER BY position, due_at
  ''', [cardId]);

  Stream<Rows> watchCategories(String cardId) => _watch(
      'SELECT id, name, position FROM task_categories WHERE card_id = ? ORDER BY position',
      [cardId]);

  Stream<Rows> watchTasks(String cardId) => _watch('''
    SELECT t.*, p.display_name AS assignee_name, s.title AS stage_title, s.due_at AS stage_due
    FROM tasks t
    LEFT JOIN profiles p ON p.id = t.assignee_id
    LEFT JOIN card_stages s ON s.id = t.stage_id
    WHERE t.card_id = ? AND t.deleted_at IS NULL
    ORDER BY t.done_at IS NOT NULL, t.due_at IS NULL, t.due_at, t.created_at
  ''', [cardId]);

  /// Orang yang bisa ditugaskan di card ini: anggota aktif tim + tamu card.
  /// Orang yang bisa ditugaskan, dengan jumlah tugas aktifnya (beban kerja).
  Stream<Rows> watchAssignable(String cardId, String teamId) => _watch('''
    SELECT m.user_id, p.display_name, 'anggota' AS kind, $_openTasks AS open_tasks
    FROM team_members m
    LEFT JOIN profiles p ON p.id = m.user_id
    WHERE m.team_id = ? AND m.status = 'aktif'
    UNION
    SELECT a.user_id, p.display_name, 'tamu' AS kind, $_openTasksGuest AS open_tasks
    FROM card_access a
    LEFT JOIN profiles p ON p.id = a.user_id
    WHERE a.card_id = ? AND a.role = 'tamu'
    ORDER BY display_name COLLATE NOCASE
  ''', [teamId, cardId]);

  static const _openTasks = '''(SELECT COUNT(*) FROM tasks t JOIN cards c ON c.id = t.card_id
      WHERE t.assignee_id = m.user_id AND t.done_at IS NULL AND t.deleted_at IS NULL
        AND c.deleted_at IS NULL AND c.archived_at IS NULL AND c.status != 'selesai')''';
  static const _openTasksGuest = '''(SELECT COUNT(*) FROM tasks t JOIN cards c ON c.id = t.card_id
      WHERE t.assignee_id = a.user_id AND t.done_at IS NULL AND t.deleted_at IS NULL
        AND c.deleted_at IS NULL AND c.archived_at IS NULL AND c.status != 'selesai')''';

  Future<void> softDelete(String taskId) => db.execute(
      'UPDATE tasks SET deleted_at = ?, updated_by = ?, updated_at = ? WHERE id = ?',
      [nowIso(), currentUserId, nowIso(), taskId]);

  /// Membatalkan hapus (tombol "Batal" di snackbar).
  Future<void> restore(String taskId) => db.execute(
      'UPDATE tasks SET deleted_at = NULL, updated_by = ?, updated_at = ? WHERE id = ?',
      [currentUserId, nowIso(), taskId]);

  Future<void> setDue(String taskId, DateTime? dueAt) => db.execute(
      'UPDATE tasks SET due_at = ?, updated_by = ?, updated_at = ? WHERE id = ?',
      [dueAt?.toUtc().toIso8601String(), currentUserId, nowIso(), taskId]);

  Future<void> setStageDue(String stageId, DateTime? dueAt) => db.execute(
      'UPDATE card_stages SET due_at = ?, updated_at = ? WHERE id = ?',
      [dueAt?.toUtc().toIso8601String(), nowIso(), stageId]);

  /// Jadwal tahap: [start] null = satu tanggal saja.
  Future<void> setStageSchedule(String stageId, DateTime? start, DateTime? dueAt) => db.execute(
      'UPDATE card_stages SET starts_at = ?, due_at = ?, updated_at = ? WHERE id = ?',
      [start?.toUtc().toIso8601String(), dueAt?.toUtc().toIso8601String(), nowIso(), stageId]);

  Future<void> addStage({
    required String cardId,
    required String teamId,
    required String title,
    DateTime? dueAt,
    DateTime? startsAt,
  }) async {
    final now = nowIso();
    await db.execute('''
      INSERT INTO card_stages (id, card_id, team_id, title, starts_at, due_at, position, created_at, updated_at)
      VALUES (uuid(), ?, ?, ?, ?, ?,
              (SELECT COALESCE(MAX(position), -1) + 1 FROM card_stages WHERE card_id = ?), ?, ?)
    ''', [cardId, teamId, title.trim(), startsAt?.toUtc().toIso8601String(), dueAt?.toUtc().toIso8601String(), cardId, now, now]);
  }

  Future<void> setStageGoal(String stageId, String? goal) => db.execute(
      'UPDATE card_stages SET goal = ?, updated_at = ? WHERE id = ?',
      [goal == null || goal.trim().isEmpty ? null : goal.trim(), nowIso(), stageId]);

  Future<void> setStageCriteria(String stageId, List<CriteriaRow> rows) => db.execute(
      'UPDATE card_stages SET criteria_table = ?, updated_at = ? WHERE id = ?', [encodeCriteria(rows), nowIso(), stageId]);

  /// Tahap aktif pilihan manual; null = kembali otomatis dari tanggal.
  Future<void> setCurrentStage(String cardId, String? stageId) => db.execute(
      'UPDATE cards SET current_stage_id = ?, updated_at = ? WHERE id = ?', [stageId, nowIso(), cardId]);

  Future<void> setStageOutcome(String stageId, String? outcome) => db.execute(
      'UPDATE card_stages SET outcome = ?, updated_at = ? WHERE id = ?',
      [outcome, nowIso(), stageId]);

  Future<void> addTask({
    required String cardId,
    required String teamId,
    required String title,
    String? categoryId,
    String? stageId,
    String? assigneeId,
    DateTime? dueAt,
    DateTime? startsAt,
    String? description,
  }) async {
    final userId = _requireUser();
    final now = nowIso();
    final text = title.trim();
    await db.execute('''
      INSERT INTO tasks (id, card_id, team_id, category_id, stage_id, title, description, assignee_id, starts_at, due_at,
                         requires_attachment, created_by, updated_by, created_at, updated_at)
      VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?, ?, ?, ?)
    ''', [
      cardId, teamId, categoryId, stageId, text.length > 200 ? text.substring(0, 200) : text,
      description == null || description.trim().isEmpty ? null : description.trim(), assigneeId,
      startsAt?.toUtc().toIso8601String(), dueAt?.toUtc().toIso8601String(), userId, userId, now, now,
    ]);
  }

  Future<void> renameTask(String taskId, String title) => db.execute(
      'UPDATE tasks SET title = ?, updated_by = ?, updated_at = ? WHERE id = ?',
      [title.trim(), currentUserId, nowIso(), taskId]);

  Future<void> setCategory(String taskId, String? categoryId) => db.execute(
      'UPDATE tasks SET category_id = ?, updated_by = ?, updated_at = ? WHERE id = ?',
      [categoryId, currentUserId, nowIso(), taskId]);

  /// Minta (atau batalkan) review pembimbing untuk satu tugas.
  Future<void> setReviewRequested(String taskId, bool requested) => db.execute(
      'UPDATE tasks SET review_requested_at = ?, review_requested_by = ?, updated_by = ?, updated_at = ? WHERE id = ?',
      [requested ? nowIso() : null, requested ? currentUserId : null, currentUserId, nowIso(), taskId]);

  Future<void> renameStage(String stageId, String title) => db.execute(
      'UPDATE card_stages SET title = ?, updated_at = ? WHERE id = ?', [title.trim(), nowIso(), stageId]);

  /// Menghapus tahap. Tugas yang terhubung tetap ada, hanya lepas dari tahap itu.
  Future<void> deleteStage(String stageId) => db.writeTransaction((tx) async {
        await tx.execute('UPDATE tasks SET stage_id = NULL, updated_at = ? WHERE stage_id = ?', [nowIso(), stageId]);
        await tx.execute('DELETE FROM card_stages WHERE id = ?', [stageId]);
      });

  /// Menukar urutan tahap dengan tetangganya (delta -1 = naik, +1 = turun).
  Future<void> moveStage(String cardId, String stageId, int delta) =>
      _move('card_stages', cardId, stageId, delta);

  Future<void> addCategory({required String cardId, required String teamId, required String name}) {
    final now = nowIso();
    return db.execute('''
      INSERT INTO task_categories (id, card_id, team_id, name, position, created_at, updated_at)
      VALUES (uuid(), ?, ?, ?,
              (SELECT COALESCE(MAX(position), -1) + 1 FROM task_categories WHERE card_id = ?), ?, ?)
    ''', [cardId, teamId, name.trim(), cardId, now, now]);
  }

  Future<void> renameCategory(String categoryId, String name) => db.execute(
      'UPDATE task_categories SET name = ?, updated_at = ? WHERE id = ?', [name.trim(), nowIso(), categoryId]);

  /// Menghapus kategori. Tugasnya tetap ada, pindah ke "Tanpa kategori".
  Future<void> deleteCategory(String categoryId) => db.writeTransaction((tx) async {
        await tx.execute(
            'UPDATE tasks SET category_id = NULL, updated_at = ? WHERE category_id = ?', [nowIso(), categoryId]);
        await tx.execute('DELETE FROM task_categories WHERE id = ?', [categoryId]);
      });

  Future<void> moveCategory(String cardId, String categoryId, int delta) =>
      _move('task_categories', cardId, categoryId, delta);

  /// Urutan dirapikan ulang (0, 1, 2, ...) lalu baris ditukar dengan tetangganya.
  Future<void> _move(String table, String cardId, String id, int delta) => db.writeTransaction((tx) async {
        final rows = await tx.getAll('SELECT id FROM $table WHERE card_id = ? ORDER BY position, created_at', [cardId]);
        final ids = [for (final r in rows) r['id'] as String];
        final from = ids.indexOf(id);
        final to = from + delta;
        if (from < 0 || to < 0 || to >= ids.length) return;
        ids
          ..removeAt(from)
          ..insert(to, id);
        final now = nowIso();
        for (var i = 0; i < ids.length; i++) {
          await tx.execute('UPDATE $table SET position = ?, updated_at = ? WHERE id = ? AND position IS NOT ?',
              [i, now, ids[i], i]);
        }
      });

  /// Tugas yang dimintakan review di satu lomba, beserta masukan terbaru
  /// pembimbing yang ditulis setelah permintaan (jika sudah ada).
  Stream<Rows> watchReviews(String cardId) => _watch('''
    SELECT t.id, t.title, t.review_requested_at, rp.display_name AS requester_name,
           (SELECT n.body FROM notes n
             WHERE n.task_id = t.id AND n.kind = 'masukan' AND n.deleted_at IS NULL
               AND julianday(n.created_at) >= julianday(t.review_requested_at)
             ORDER BY n.created_at DESC LIMIT 1) AS feedback,
           (SELECT ap.display_name FROM notes n LEFT JOIN profiles ap ON ap.id = n.author_id
             WHERE n.task_id = t.id AND n.kind = 'masukan' AND n.deleted_at IS NULL
               AND julianday(n.created_at) >= julianday(t.review_requested_at)
             ORDER BY n.created_at DESC LIMIT 1) AS reviewer_name
    FROM tasks t
    LEFT JOIN profiles rp ON rp.id = t.review_requested_by
    WHERE t.card_id = ? AND t.deleted_at IS NULL AND t.review_requested_at IS NOT NULL
    ORDER BY feedback IS NOT NULL, t.review_requested_at DESC
  ''', [cardId]);

  Future<void> setDone(String taskId, bool done) => db.execute(
      'UPDATE tasks SET done_at = ?, done_by = ?, updated_by = ?, updated_at = ? WHERE id = ?',
      [done ? nowIso() : null, done ? currentUserId : null, currentUserId, nowIso(), taskId]);

  Future<void> assign(String taskId, String? userId) => db.execute(
      'UPDATE tasks SET assignee_id = ?, updated_by = ?, updated_at = ? WHERE id = ?',
      [userId, currentUserId, nowIso(), taskId]);
}

// ---------------------------------------------------------------------------
// Catatan dan keputusan (selalu menambah, tidak diedit)
// ---------------------------------------------------------------------------

class NoteRepository {
  Stream<Rows> watchNotes(String cardId) => _watch('''
    SELECT n.*, p.display_name AS author_name
    FROM notes n
    LEFT JOIN profiles p ON p.id = n.author_id
    WHERE n.card_id = ? AND n.deleted_at IS NULL
    ORDER BY n.pinned_at IS NULL, n.pinned_at DESC, n.created_at DESC
  ''', [cardId]);

  Future<void> addNote({
    required String cardId,
    required String teamId,
    required String kind,
    required String body,
    String? taskId,
    List<String> mentions = const [],
  }) async {
    final userId = _requireUser();
    final now = nowIso();
    await db.execute('''
      INSERT INTO notes (id, card_id, team_id, task_id, kind, body, mentions, author_id, created_at, updated_at)
      VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''', [cardId, teamId, taskId, kind, body.trim(), mentions.isEmpty ? null : jsonEncode(mentions), userId, now, now]);
  }

  Future<void> setPinned(String noteId, bool pinned) => db.execute(
      'UPDATE notes SET pinned_at = ?, updated_at = ? WHERE id = ?',
      [pinned ? nowIso() : null, nowIso(), noteId]);

  Future<void> softDelete(String noteId) => db.execute(
      'UPDATE notes SET deleted_at = ?, updated_at = ? WHERE id = ?', [nowIso(), nowIso(), noteId]);

  /// Membatalkan hapus (penulis atau ketua; aturan yang sama ada di server).
  Future<void> restore(String noteId) => db.execute(
      'UPDATE notes SET deleted_at = NULL, updated_at = ? WHERE id = ?', [nowIso(), noteId]);
}

// ---------------------------------------------------------------------------
// Berkas: link atau unggahan ke Supabase Storage, bisa disimpan offline
// ---------------------------------------------------------------------------

/// Bucket privat di Supabase Storage (lihat migration storage).
const fileBucket = 'card-files';

/// Batas ukuran unggahan, sama dengan batas bucket di server.
const maxUploadBytes = 20 * 1024 * 1024;

class FileRepository {
  Stream<Rows> watchFiles(String cardId) => _watch('''
    SELECT f.*, o.local_path, p.display_name AS uploader_name
    FROM files f
    LEFT JOIN offline_files o ON o.id = f.id
    LEFT JOIN profiles p ON p.id = f.uploaded_by
    WHERE f.card_id = ? AND f.deleted_at IS NULL
    ORDER BY f.category, f.created_at DESC
  ''', [cardId]);

  /// Menautkan link (mis. Google Drive). Jika ditautkan ke persyaratan,
  /// to-do itu ikut selesai (server melakukan hal yang sama lewat trigger).
  Future<void> attachLink({
    required String cardId,
    required String teamId,
    required String title,
    required String url,
    String category = 'lampiran',
    String? taskId,
    String? folderId,
  }) async {
    final userId = _requireUser();
    final now = nowIso();
    url = normalizeUrl(url);
    await db.writeTransaction((tx) async {
      await tx.execute('''
        INSERT INTO files (id, card_id, team_id, task_id, category, folder_id, title, kind, url, uploaded_by,
                           created_at, updated_at)
        VALUES (uuid(), ?, ?, ?, ?, ?, ?, 'link', ?, ?, ?, ?)
      ''', [cardId, teamId, taskId, category, folderId, title.trim(), url.trim(), userId, now, now]);
      await _completeRequirement(tx, taskId, userId, now);
    });
  }

  /// Mengunggah file ke Storage (wajib online), lalu mencatatnya di lomba.
  /// Jalur: `<team_id>/<card_id>/<id>-<nama>`, sesuai aturan bucket.
  Future<void> upload({
    required String cardId,
    required String teamId,
    required String title,
    required String fileName,
    required Uint8List bytes,
    String? mimeType,
    String category = 'lampiran',
    String? taskId,
    String? folderId,
    String? thumbData,
  }) async {
    if (bytes.length > maxUploadBytes) {
      throw StateError('File lebih dari 20 MB. Simpan di Google Drive lalu tempel link-nya.');
    }
    final userId = _requireUser();
    final id = (await db.get('SELECT uuid() AS id'))['id'] as String;
    final path = '$teamId/$cardId/$id-${_safeName(fileName)}';
    await supabase.storage.from(fileBucket).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: mimeType, upsert: false),
        );
    final now = nowIso();
    await db.writeTransaction((tx) async {
      await tx.execute('''
        INSERT INTO files (id, card_id, team_id, task_id, category, folder_id, title, kind, storage_path, size_bytes,
                           mime_type, thumb_data, uploaded_by, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, 'upload', ?, ?, ?, ?, ?, ?, ?)
      ''', [id, cardId, teamId, taskId, category, folderId, title.trim(), path, bytes.length, mimeType, thumbData, userId, now, now]);
      await _completeRequirement(tx, taskId, userId, now);
    });
  }

  Future<void> _completeRequirement(dynamic tx, String? taskId, String userId, String now) async {
    if (taskId == null) return;
    await tx.execute('''
      UPDATE tasks SET done_at = ?, done_by = ?, updated_at = ?
      WHERE id = ? AND requires_attachment = 1 AND done_at IS NULL
    ''', [now, userId, now, taskId]);
  }

  /// Isi berkas unggahan, untuk pratinjau di dalam app.
  Future<Uint8List> download(String storagePath) => supabase.storage.from(fileBucket).download(storagePath);

  Future<void> rename(String fileId, String title) => db.execute(
      'UPDATE files SET title = ?, updated_at = ? WHERE id = ?', [title.trim(), nowIso(), fileId]);

  /// Link sementara (10 menit) untuk membuka berkas unggahan lewat browser.
  Future<String> signedUrl(String storagePath) =>
      supabase.storage.from(fileBucket).createSignedUrl(storagePath, 600);

  /// Menghapus berkas dari lomba. Berkas unggahan juga dihapus dari Storage
  /// bila sedang online (kalau gagal, cukup barisnya yang hilang dari app).
  Future<void> delete(Map<String, dynamic> file) async {
    final id = file['id'] as String;
    final path = file['storage_path'] as String?;
    if (file['kind'] == 'upload' && path != null) {
      try {
        await supabase.storage.from(fileBucket).remove([path]);
      } catch (_) {
        // Offline atau sudah terhapus: lanjutkan.
      }
    }
    await offlineFiles.remove(id);
    await db.execute('UPDATE files SET deleted_at = ?, updated_at = ? WHERE id = ?', [nowIso(), nowIso(), id]);
  }

  String _safeName(String name) {
    final cleaned = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '_');
    final trimmed = cleaned.length > 80 ? cleaned.substring(cleaned.length - 80) : cleaned;
    return trimmed.isEmpty ? 'berkas' : trimmed;
  }
}

/// Salinan berkas di HP untuk dibuka tanpa sinyal. Dibersihkan saat lombanya
/// diarsipkan, dihapus, atau berkasnya dihapus.
class OfflineFiles {
  Future<Directory> _dir() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory(p.join(base.path, 'berkas'));
    if (!dir.existsSync()) await dir.create(recursive: true);
    return dir;
  }

  /// Mengunduh berkas unggahan ke HP (wajib online). Mengembalikan jalurnya.
  Future<String> save(Map<String, dynamic> file) async {
    final id = file['id'] as String;
    final storagePath = file['storage_path'] as String?;
    if (storagePath == null) throw StateError('Hanya berkas unggahan yang bisa disimpan offline.');
    final bytes = await supabase.storage.from(fileBucket).download(storagePath);
    final dir = await _dir();
    final name = storagePath.split('/').last;
    final target = File(p.join(dir.path, name));
    await target.writeAsBytes(bytes, flush: true);
    await db.execute('''
      INSERT OR REPLACE INTO offline_files (id, card_id, local_path, size_bytes, saved_at)
      VALUES (?, ?, ?, ?, ?)
    ''', [id, file['card_id'], target.path, bytes.length, nowIso()]);
    return target.path;
  }

  Future<void> remove(String fileId) async {
    final row = await db.getOptional('SELECT local_path FROM offline_files WHERE id = ?', [fileId]);
    final path = row?['local_path'] as String?;
    if (path != null) {
      final f = File(path);
      if (f.existsSync()) await f.delete();
    }
    await db.execute('DELETE FROM offline_files WHERE id = ?', [fileId]);
  }

  Future<void> removeForCard(String cardId) async {
    final rows = await db.getAll('SELECT id FROM offline_files WHERE card_id = ?', [cardId]);
    for (final r in rows) {
      await remove(r['id'] as String);
    }
  }

  /// Membersihkan salinan milik lomba yang diarsipkan/dihapus atau berkas yang
  /// sudah dihapus. Dipanggil saat app dibuka dan setelah lomba diarsipkan.
  Future<void> cleanUp() async {
    final rows = await db.getAll('''
      SELECT o.id FROM offline_files o
      LEFT JOIN files f ON f.id = o.id
      LEFT JOIN cards c ON c.id = o.card_id
      WHERE f.id IS NULL OR f.deleted_at IS NOT NULL OR c.id IS NULL
         OR c.archived_at IS NOT NULL OR c.deleted_at IS NOT NULL
    ''');
    for (final r in rows) {
      await remove(r['id'] as String);
    }
  }

  /// Menghapus semua salinan offline di HP ini (berkas aslinya tetap di server).
  Future<void> removeAll() async {
    final rows = await db.getAll('SELECT id FROM offline_files');
    for (final r in rows) {
      await remove(r['id'] as String);
    }
  }

  /// Total ukuran salinan offline (untuk layar Akun).
  Stream<int> watchTotalBytes() => _watch('SELECT COALESCE(SUM(size_bytes), 0) AS n FROM offline_files')
      .map((rows) => rows.isEmpty ? 0 : (rows.first['n'] as num? ?? 0).toInt());
}

// ---------------------------------------------------------------------------
// Ajakan ketemu: polling waktu per lomba (khusus anggota tim)
// ---------------------------------------------------------------------------

class PollRepository {
  Stream<Rows> watchPolls(String cardId) => _watch('''
    SELECT q.*, p.display_name AS creator_name,
           (SELECT o.starts_at FROM meeting_poll_options o WHERE o.id = q.decided_option_id) AS decided_at
    FROM meeting_polls q
    LEFT JOIN profiles p ON p.id = q.created_by
    WHERE q.card_id = ?
    ORDER BY q.decided_option_id IS NOT NULL, q.created_at DESC
  ''', [cardId]);

  /// Pilihan waktu satu polling, dengan jumlah suara, pemilih, dan suaraku.
  Stream<Rows> watchOptions(String pollId) => _watch('''
    SELECT o.id, o.starts_at,
           (SELECT COUNT(*) FROM meeting_poll_votes v WHERE v.option_id = o.id) AS votes,
           (SELECT group_concat(COALESCE(p.display_name, '?'), ', ')
              FROM meeting_poll_votes v LEFT JOIN profiles p ON p.id = v.user_id
             WHERE v.option_id = o.id) AS voters,
           EXISTS (SELECT 1 FROM meeting_poll_votes v WHERE v.option_id = o.id AND v.user_id = ?) AS mine
    FROM meeting_poll_options o
    WHERE o.poll_id = ?
    ORDER BY o.starts_at
  ''', [currentUserId, pollId]);

  Future<void> create({
    required String cardId,
    required String teamId,
    required String title,
    required List<DateTime> options,
  }) async {
    final userId = _requireUser();
    final now = nowIso();
    await db.writeTransaction((tx) async {
      final pollId = (await tx.get('SELECT uuid() AS id'))['id'] as String;
      await tx.execute('''
        INSERT INTO meeting_polls (id, team_id, card_id, title, created_by, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, ?)
      ''', [pollId, teamId, cardId, title.trim(), userId, now, now]);
      for (final start in options) {
        await tx.execute('''
          INSERT INTO meeting_poll_options (id, poll_id, team_id, starts_at, created_at)
          VALUES (uuid(), ?, ?, ?, ?)
        ''', [pollId, teamId, start.toUtc().toIso8601String(), now]);
      }
    });
  }

  Future<void> toggleVote({required String pollId, required String optionId, required String teamId}) async {
    final userId = _requireUser();
    final existing =
        await db.getOptional('SELECT id FROM meeting_poll_votes WHERE option_id = ? AND user_id = ?', [optionId, userId]);
    if (existing != null) {
      await db.execute('DELETE FROM meeting_poll_votes WHERE id = ?', [existing['id']]);
    } else {
      await db.execute('''
        INSERT INTO meeting_poll_votes (id, poll_id, option_id, team_id, user_id, created_at)
        VALUES (uuid(), ?, ?, ?, ?, ?)
      ''', [pollId, optionId, teamId, userId, nowIso()]);
    }
  }

  Future<void> decide(String pollId, String? optionId) => db.execute(
      'UPDATE meeting_polls SET decided_option_id = ?, updated_at = ? WHERE id = ?', [optionId, nowIso(), pollId]);

  Future<void> delete(String pollId) => db.writeTransaction((tx) async {
        await tx.execute('DELETE FROM meeting_poll_votes WHERE poll_id = ?', [pollId]);
        await tx.execute('DELETE FROM meeting_poll_options WHERE poll_id = ?', [pollId]);
        await tx.execute('DELETE FROM meeting_polls WHERE id = ?', [pollId]);
      });
}

// ---------------------------------------------------------------------------
// Akun: profil, tim, prestasi, dan pengaturan di HP ini
// ---------------------------------------------------------------------------

class AccountRepository {
  Future<void> rename(String name) {
    final userId = _requireUser();
    return db.execute('UPDATE profiles SET display_name = ?, updated_at = ? WHERE id = ?', [name.trim(), nowIso(), userId]);
  }

  /// Foto profil: [photo] = JPEG base64 dari galeri, [preset] = "semi:lime"
  /// (karakter) atau "inisial:nama". Keduanya null = foto akun Google (jika ada).
  Future<void> setAvatar({String? photo, String? preset}) {
    final userId = _requireUser();
    return db.execute('UPDATE profiles SET avatar_data = ?, avatar_preset = ?, updated_at = ? WHERE id = ?',
        [photo, preset, nowIso(), userId]);
  }

  /// Semua profil yang tersinkron (aku, rekan setim, tamu) untuk foto profil.
  Stream<Rows> watchAvatars() =>
      _watch('SELECT id, display_name, avatar_url, avatar_data, avatar_preset FROM profiles');

  Stream<Rows> watchMyProfile() => _watch(
      'SELECT id, display_name, avatar_url, avatar_data, avatar_preset FROM profiles WHERE id = ?', [currentUserId]);

  /// Lomba juara dan finalis dari semua timku.
  Stream<Rows> watchAchievements() => _watch('''
    SELECT c.id, c.title, c.result, c.result_rank, t.name AS team_name
    FROM cards c
    JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ? AND m.status = 'aktif'
    LEFT JOIN teams t ON t.id = c.team_id
    WHERE c.deleted_at IS NULL AND c.result IN ('juara', 'finalis')
    ORDER BY c.updated_at DESC
  ''', [currentUserId]);

  Stream<String?> watchSetting(String key) => _watch('SELECT value FROM app_settings WHERE id = ?', [key])
      .map((rows) => rows.isEmpty ? null : rows.first['value'] as String?);

  Future<String?> getSetting(String key) async =>
      (await db.getOptional('SELECT value FROM app_settings WHERE id = ?', [key]))?['value'] as String?;

  Future<void> setSetting(String key, String? value) => value == null
      ? db.execute('DELETE FROM app_settings WHERE id = ?', [key])
      : db.execute('INSERT OR REPLACE INTO app_settings (id, value) VALUES (?, ?)', [key, value]);
}

// ---------------------------------------------------------------------------
// Beranda "Hari ini" (lintas tim dan card)
// ---------------------------------------------------------------------------

class TodayRepository {
  /// Tugas terbuka milikku dari semua card aktif.
  Stream<Rows> watchMyOpenTasks() => _watch('''
    SELECT t.id, t.title, t.due_at, t.card_id, t.team_id, t.requires_attachment, t.stage_id,
           c.title AS card_title, tm.name AS team_name, s.title AS stage_title, s.due_at AS stage_due
    FROM tasks t
    JOIN cards c ON c.id = t.card_id
    LEFT JOIN teams tm ON tm.id = c.team_id
    LEFT JOIN card_stages s ON s.id = t.stage_id
    WHERE t.assignee_id = ? AND t.done_at IS NULL AND t.deleted_at IS NULL
      AND c.archived_at IS NULL AND c.deleted_at IS NULL
    ORDER BY t.due_at IS NULL, t.due_at, t.created_at
  ''', [currentUserId]);

  /// Semua tahapan lomba berjalan di timku (untuk kartu "Tahap sekarang"),
  /// lengkap dengan jumlah tugas per tahap. Tahap aktif dipilih di Dart.
  Stream<Rows> watchStageNow() => _watch('''
    SELECT c.id AS card_id, c.title AS card_title, c.kind, c.logo_data, c.current_stage_id, c.team_id,
           s.id, s.title, s.starts_at, s.due_at, s.position, s.outcome, s.goal,
           (SELECT COUNT(*) FROM tasks t WHERE t.stage_id = s.id AND t.deleted_at IS NULL) AS total,
           (SELECT COUNT(*) FROM tasks t WHERE t.stage_id = s.id AND t.deleted_at IS NULL
              AND t.done_at IS NOT NULL) AS done
    FROM cards c
    JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ? AND m.status = 'aktif'
    JOIN card_stages s ON s.card_id = c.id
    WHERE c.deleted_at IS NULL AND c.archived_at IS NULL AND c.status != 'selesai'
    ORDER BY c.updated_at DESC
  ''', [currentUserId]);

  /// Tahapan yang belum ada hasilnya, berurutan dari deadline terdekat.
  Stream<Rows> watchUpcomingStages() => _watch('''
    SELECT s.id, s.title, s.due_at, s.card_id, c.title AS card_title
    FROM card_stages s
    JOIN cards c ON c.id = s.card_id
    WHERE s.outcome IS NULL AND s.due_at IS NOT NULL
      AND c.archived_at IS NULL AND c.deleted_at IS NULL
    ORDER BY s.due_at
    LIMIT 20
  ''');

  /// Untuk pembimbing: tugas yang diminta direview dan belum diberi masukan
  /// sejak permintaan itu.
  Stream<Rows> watchReviewQueue() => _watch('''
    SELECT t.id, t.title, t.card_id, c.title AS card_title, t.review_requested_at,
           rp.display_name AS requester_name
    FROM tasks t
    JOIN cards c ON c.id = t.card_id
    JOIN card_access a ON a.card_id = t.card_id AND a.user_id = ? AND a.role = 'pembimbing'
    LEFT JOIN profiles rp ON rp.id = t.review_requested_by
    WHERE t.deleted_at IS NULL AND t.review_requested_at IS NOT NULL
      AND c.deleted_at IS NULL AND c.archived_at IS NULL
      AND NOT EXISTS (
        SELECT 1 FROM notes n
        WHERE n.task_id = t.id AND n.kind = 'masukan' AND n.deleted_at IS NULL
          AND julianday(n.created_at) >= julianday(t.review_requested_at))
    ORDER BY t.review_requested_at
  ''', [currentUserId]);

  Stream<Rows> watchPinnedCards() => _watch(
      _cardSummarySql(
          'c.archived_at IS NULL AND EXISTS (SELECT 1 FROM card_pins q WHERE q.card_id = c.id AND q.user_id = ?1)'),
      [currentUserId]);

  /// Jumlah lomba yang masih berjalan (belum selesai, tidak diarsipkan).
  Stream<int> watchActiveCount() => _watch(
        "SELECT COUNT(*) AS n FROM cards WHERE deleted_at IS NULL AND archived_at IS NULL AND status != 'selesai'",
      ).map((rows) => rows.isEmpty ? 0 : (rows.first['n'] as num? ?? 0).toInt());

  /// Nama tampilan pengguna yang sedang login (untuk sapaan).
  Stream<String?> watchMyName() => _watch('SELECT display_name FROM profiles WHERE id = ?', [currentUserId])
      .map((rows) => rows.isEmpty ? null : rows.first['display_name'] as String?);
}

// ---------------------------------------------------------------------------
// Tujuan "bagikan dari WA": card aktif yang bisa kutulisi
// ---------------------------------------------------------------------------

class ShareTargetRepository {
  Stream<Rows> watchWritableCards() => _watch('''
    SELECT c.id, c.team_id, c.title, c.kind, t.name AS team_name,
           EXISTS (SELECT 1 FROM card_pins p WHERE p.card_id = c.id AND p.user_id = ?) AS pinned
    FROM cards c
    LEFT JOIN teams t ON t.id = c.team_id
    WHERE c.archived_at IS NULL AND c.deleted_at IS NULL
      AND (
        EXISTS (SELECT 1 FROM team_members m
                WHERE m.team_id = c.team_id AND m.user_id = ? AND m.status = 'aktif')
        OR EXISTS (SELECT 1 FROM card_access a
                   WHERE a.card_id = c.id AND a.user_id = ? AND a.role = 'tamu')
      )
    ORDER BY pinned DESC, c.updated_at DESC
  ''', [currentUserId, currentUserId, currentUserId]);
}

// ---------------------------------------------------------------------------
// Perubahan yang ditolak server
// ---------------------------------------------------------------------------

class RejectedChangesRepository {
  Stream<Rows> watch() =>
      _watch('SELECT * FROM rejected_changes ORDER BY created_at DESC');

  Future<void> clear() => db.execute('DELETE FROM rejected_changes');
}

/// Folder awal setiap lomba baru.
const defaultFolders = ['Administrasi', 'Referensi', 'Data primer', 'Data sekunder', 'Deliverable', 'Dokumentasi'];

final teamRepo = TeamRepository();
final cardRepo = CardRepository();
final taskRepo = TaskRepository();
final noteRepo = NoteRepository();
final fileRepo = FileRepository();
final offlineFiles = OfflineFiles();
final pollRepo = PollRepository();
final accountRepo = AccountRepository();
final todayRepo = TodayRepository();
final rejectedRepo = RejectedChangesRepository();
final shareTargetRepo = ShareTargetRepository();
