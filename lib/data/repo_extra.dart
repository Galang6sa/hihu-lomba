part of 'repositories.dart';

// ---------------------------------------------------------------------------
// Folder berkas bertingkat
// ---------------------------------------------------------------------------

class FolderRepository {
  /// Semua folder satu lomba (untuk pemilih folder dan jalur).
  Stream<Rows> watchAll(String cardId) => _watch(
      'SELECT id, parent_id, name, position FROM file_folders WHERE card_id = ? ORDER BY position, name COLLATE NOCASE',
      [cardId]);

  /// Isi satu folder (null = akar lomba), dengan jumlah isinya.
  Stream<Rows> watchChildren(String cardId, String? parentId) => _watch('''
    SELECT f.id, f.parent_id, f.name, f.position,
           (SELECT COUNT(*) FROM files x WHERE x.folder_id = f.id AND x.deleted_at IS NULL) AS file_count,
           (SELECT COUNT(*) FROM file_folders y WHERE y.parent_id = f.id) AS folder_count
    FROM file_folders f
    WHERE f.card_id = ?1 AND ((?2 IS NULL AND f.parent_id IS NULL) OR f.parent_id = ?2)
    ORDER BY f.position, f.name COLLATE NOCASE
  ''', [cardId, parentId]);

  /// Berkas di satu folder (null = akar; termasuk berkas yang foldernya belum sampai).
  Stream<Rows> watchFiles(String cardId, String? folderId) => _watch('''
    SELECT f.*, o.local_path, p.display_name AS uploader_name
    FROM files f
    LEFT JOIN offline_files o ON o.id = f.id
    LEFT JOIN profiles p ON p.id = f.uploaded_by
    WHERE f.card_id = ?1 AND f.deleted_at IS NULL
      AND ((?2 IS NULL AND (f.folder_id IS NULL OR NOT EXISTS (SELECT 1 FROM file_folders d WHERE d.id = f.folder_id)))
           OR f.folder_id = ?2)
    ORDER BY f.created_at DESC
  ''', [cardId, folderId]);

  Stream<int> watchFileCount(String cardId) =>
      _watch('SELECT COUNT(*) AS n FROM files WHERE card_id = ? AND deleted_at IS NULL', [cardId])
          .map((r) => r.isEmpty ? 0 : (r.first['n'] as num? ?? 0).toInt());

  Future<String> create({required String cardId, required String teamId, String? parentId, required String name}) async {
    final userId = _requireUser();
    final now = nowIso();
    final id = (await db.get('SELECT uuid() AS id'))['id'] as String;
    final next = await db.get(
        'SELECT COALESCE(MAX(position), -1) + 1 AS p FROM file_folders WHERE card_id = ?1 AND ((?2 IS NULL AND parent_id IS NULL) OR parent_id = ?2)',
        [cardId, parentId]);
    await db.execute('''
      INSERT INTO file_folders (id, card_id, team_id, parent_id, name, position, created_by, created_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''', [id, cardId, teamId, parentId, name.trim(), (next['p'] as num? ?? 0).toInt(), userId, now, now]);
    return id;
  }

  Future<void> rename(String folderId, String name) =>
      db.execute('UPDATE file_folders SET name = ?, updated_at = ? WHERE id = ?', [name.trim(), nowIso(), folderId]);

  /// Menghapus folder tanpa kehilangan isi: subfolder dan berkasnya naik ke induk.
  Future<void> delete(String folderId) => db.writeTransaction((tx) async {
        final row = await tx.getOptional('SELECT parent_id FROM file_folders WHERE id = ?', [folderId]);
        if (row == null) return;
        final parent = row['parent_id'] as String?;
        final now = nowIso();
        await tx.execute('UPDATE file_folders SET parent_id = ?, updated_at = ? WHERE parent_id = ?', [parent, now, folderId]);
        await tx.execute('UPDATE files SET folder_id = ?, updated_at = ? WHERE folder_id = ?', [parent, now, folderId]);
        await tx.execute('DELETE FROM file_folders WHERE id = ?', [folderId]);
      });

  /// Id folder ini beserta semua turunannya (untuk mencegah folder masuk ke dirinya sendiri).
  Future<Set<String>> descendants(String folderId) async {
    final rows = await db.getAll('''
      WITH RECURSIVE sub(id) AS (
        SELECT id FROM file_folders WHERE id = ?
        UNION ALL
        SELECT f.id FROM file_folders f JOIN sub ON f.parent_id = sub.id
      )
      SELECT id FROM sub
    ''', [folderId]);
    return rows.map((r) => r['id'] as String).toSet();
  }

  Future<void> moveFolder(String folderId, String? newParentId) async {
    if (newParentId != null && (await descendants(folderId)).contains(newParentId)) {
      throw StateError('Folder tidak bisa dipindah ke dalam dirinya sendiri.');
    }
    await db.execute('UPDATE file_folders SET parent_id = ?, updated_at = ? WHERE id = ?', [newParentId, nowIso(), folderId]);
  }

  Future<void> moveFile(String fileId, String? folderId) =>
      db.execute('UPDATE files SET folder_id = ?, updated_at = ? WHERE id = ?', [folderId, nowIso(), fileId]);

  /// Jalur dari akar sampai folder ini (untuk breadcrumb).
  Future<Rows> path(String folderId) async {
    final rows = await db.getAll('''
      WITH RECURSIVE up(id, parent_id, name, depth) AS (
        SELECT id, parent_id, name, 0 FROM file_folders WHERE id = ?
        UNION ALL
        SELECT f.id, f.parent_id, f.name, up.depth + 1 FROM file_folders f JOIN up ON f.id = up.parent_id
        WHERE up.depth < 20
      )
      SELECT id, name FROM up ORDER BY depth DESC
    ''', [folderId]);
    return rows.map((r) => Map<String, dynamic>.of(r)).toList();
  }

  /// Folder di akar lomba dengan nama ini (tanpa beda huruf besar), dibuat jika belum ada.
  Future<String> ensureRoot({required String cardId, required String teamId, required String name}) async {
    final row = await db.getOptional(
        'SELECT id FROM file_folders WHERE card_id = ? AND parent_id IS NULL AND lower(name) = lower(?) LIMIT 1',
        [cardId, name]);
    if (row != null) return row['id'] as String;
    return create(cardId: cardId, teamId: teamId, name: name);
  }

  Future<String?> findRoot(String cardId, String name) async => (await db.getOptional(
          'SELECT id FROM file_folders WHERE card_id = ? AND parent_id IS NULL AND lower(name) = lower(?) LIMIT 1',
          [cardId, name]))?['id'] as String?;

  /// Foto unggahan satu lomba, atau semua lomba satu tim.
  Stream<Rows> watchPhotos({String? cardId, String? teamId}) => _watch('''
    SELECT f.id, f.card_id, f.title, f.storage_path, f.size_bytes, f.created_at, f.kind, f.mime_type,
           o.local_path, c.title AS card_title, p.display_name AS uploader_name
    FROM files f
    JOIN cards c ON c.id = f.card_id
    LEFT JOIN offline_files o ON o.id = f.id
    LEFT JOIN profiles p ON p.id = f.uploaded_by
    WHERE f.deleted_at IS NULL AND f.kind = 'upload' AND f.mime_type LIKE 'image/%'
      AND c.deleted_at IS NULL
      AND (?1 IS NULL OR f.card_id = ?1) AND (?2 IS NULL OR f.team_id = ?2)
    ORDER BY f.created_at DESC
  ''', [cardId, teamId]);
}

// ---------------------------------------------------------------------------
// Isi lomba tambahan: tabel objektif, logo, tanggal mulai, duplikat, impor AI
// ---------------------------------------------------------------------------

class LombaExtras {
  Future<void> setCriteria(String cardId, List<CriteriaRow> rows) =>
      cardRepo.updateFields(cardId, {'criteria_table': encodeCriteria(rows)});

  Future<void> setPrizes(String cardId, List<PrizeRow> rows) =>
      cardRepo.updateFields(cardId, {'prizes_table': encodePrizes(rows)});

  Future<void> setCardLogo(String cardId, String? base64) => cardRepo.updateFields(cardId, {'logo_data': base64});

  /// Logo tim (khusus ketua; aturan yang sama ada di server). Tim yang baru
  /// dibuat mungkin belum sampai ke HP, jadi logonya dikirim langsung.
  Future<void> setTeamLogo(String teamId, String? base64) async {
    final local = await db.getOptional('SELECT id FROM teams WHERE id = ?', [teamId]);
    if (local != null) {
      await db.execute('UPDATE teams SET logo_data = ?, updated_at = ? WHERE id = ?', [base64, nowIso(), teamId]);
    } else {
      await supabase.from('teams').update({'logo_data': base64}).eq('id', teamId);
    }
  }

  /// Kode gabung tim baru (langsung dari server; data HP mungkin belum sampai).
  Future<String?> joinCode(String teamId) async {
    final local = await db.getOptional('SELECT join_code FROM teams WHERE id = ?', [teamId]);
    if (local?['join_code'] != null) return local!['join_code'] as String;
    final row = await supabase.from('teams').select('join_code').eq('id', teamId).maybeSingle();
    return row?['join_code'] as String?;
  }

  /// Merapikan lomba baru dari stepper: tahapan + tanggal, detail, hasil bedah
  /// guidebook, dan penanggung jawab per kategori.
  Future<void> setupNewLomba({
    required String cardId,
    required String teamId,
    required List<ImportedStage> stages,
    Map<String, Object?> fields = const {},
    GuidebookImport? imported,
    Map<String, String> assignments = const {},
  }) async {
    final now = nowIso();
    await db.writeTransaction((tx) async {
      await tx.execute('DELETE FROM card_stages WHERE card_id = ?', [cardId]);
      for (var i = 0; i < stages.length; i++) {
        final s = stages[i];
        if (s.title.trim().isEmpty) continue;
        await tx.execute('''
          INSERT INTO card_stages (id, card_id, team_id, title, starts_at, due_at, position, criteria_table, created_at, updated_at)
          VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''', [
          cardId, teamId, s.title.trim(), s.start?.toUtc().toIso8601String(), s.due?.toUtc().toIso8601String(), i,
          encodeCriteria(s.criteria), now, now,
        ]);
      }
    });
    if (fields.isNotEmpty) await cardRepo.updateFields(cardId, fields);
    if (imported != null) {
      await applyImport(
        cardId: cardId,
        teamId: teamId,
        data: GuidebookImport(
          // Tahap sudah dibuat di atas; dikirim lagi supaya berkas wajib per
          // tahap ikut dibuat dan tertaut ke tahapnya.
          stages: stages.where((s) => s.deliverables.isNotEmpty).toList(),
          organizer: imported.organizer,
          guidebookUrl: imported.guidebookUrl,
          theme: imported.theme,
          requirements: imported.requirements,
          deliverables: imported.deliverables,
          criteria: imported.criteria,
          prizes: imported.prizes,
          notes: imported.notes,
        ),
      );
    }
    for (final e in assignments.entries) {
      final row = await db.getOptional(
          'SELECT id FROM task_categories WHERE card_id = ? AND lower(name) = lower(?) LIMIT 1', [cardId, e.key]);
      if (row != null) await assignCategory(cardId: cardId, categoryId: row['id'] as String, userId: e.value);
    }
  }

  Future<void> setStart(String taskId, DateTime? start) => db.execute(
      'UPDATE tasks SET starts_at = ?, updated_by = ?, updated_at = ? WHERE id = ?',
      [start?.toUtc().toIso8601String(), currentUserId, nowIso(), taskId]);

  /// Menyalin lomba (tanpa tanggal, hasil, penugasan, catatan, dan berkas)
  /// ke tim [teamId]. Cocok untuk lomba yang diikuti tiap tahun.
  Future<String> duplicate({required String sourceCardId, required String teamId}) async {
    final userId = _requireUser();
    final now = nowIso();
    return db.writeTransaction((tx) async {
      Future<String> newId() async => (await tx.get('SELECT uuid() AS id'))['id'] as String;
      final src = await tx.get('SELECT * FROM cards WHERE id = ?', [sourceCardId]);
      final cardId = await newId();
      final title = '${src['title'] ?? 'Lomba'} (salinan)';
      await tx.execute('''
        INSERT INTO cards (id, team_id, title, organizer, guidebook_url, kind, status, target, criteria, main_idea,
                           criteria_table, prizes_table, logo_data, created_by, updated_by, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, 'diincar', ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''', [
        cardId, teamId, title.length > 160 ? title.substring(0, 160) : title, src['organizer'], src['guidebook_url'],
        src['kind'] ?? 'lainnya', src['target'], src['criteria'], src['main_idea'], src['criteria_table'],
        src['prizes_table'], src['logo_data'], userId, userId, now, now,
      ]);

      final categoryMap = <String, String>{};
      for (final c in await tx.getAll('SELECT id, name, position FROM task_categories WHERE card_id = ? ORDER BY position', [sourceCardId])) {
        final id = await newId();
        categoryMap[c['id'] as String] = id;
        await tx.execute('''
          INSERT INTO task_categories (id, card_id, team_id, name, position, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)
        ''', [id, cardId, teamId, c['name'], c['position'], now, now]);
      }
      final stageMap = <String, String>{};
      for (final s in await tx.getAll('SELECT id, title, position FROM card_stages WHERE card_id = ? ORDER BY position', [sourceCardId])) {
        final id = await newId();
        stageMap[s['id'] as String] = id;
        await tx.execute('''
          INSERT INTO card_stages (id, card_id, team_id, title, position, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)
        ''', [id, cardId, teamId, s['title'], s['position'], now, now]);
      }
      for (final t in await tx.getAll(
          'SELECT title, description, category_id, stage_id, requires_attachment FROM tasks WHERE card_id = ? AND deleted_at IS NULL ORDER BY created_at',
          [sourceCardId])) {
        await tx.execute('''
          INSERT INTO tasks (id, card_id, team_id, category_id, stage_id, title, description, requires_attachment,
                             created_by, updated_by, created_at, updated_at)
          VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''', [
          cardId, teamId, categoryMap[t['category_id']], stageMap[t['stage_id']], t['title'], t['description'],
          asIntValue(t['requires_attachment']), userId, userId, now, now,
        ]);
      }
      // Struktur folder (tanpa isinya), induk lebih dulu.
      final folders = await tx.getAll('SELECT id, parent_id, name, position FROM file_folders WHERE card_id = ?', [sourceCardId]);
      final folderMap = <String, String>{};
      var pending = folders.map((f) => Map<String, dynamic>.of(f)).toList();
      for (var guard = 0; pending.isNotEmpty && guard < 20; guard++) {
        final next = <Map<String, dynamic>>[];
        for (final f in pending) {
          final parent = f['parent_id'] as String?;
          if (parent != null && !folderMap.containsKey(parent)) {
            next.add(f);
            continue;
          }
          final id = await newId();
          folderMap[f['id'] as String] = id;
          await tx.execute('''
            INSERT INTO file_folders (id, card_id, team_id, parent_id, name, position, created_by, created_at, updated_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
          ''', [id, cardId, teamId, parent == null ? null : folderMap[parent], f['name'], f['position'], userId, now, now]);
        }
        pending = next;
      }
      return cardId;
    });
  }

  /// Menerapkan hasil bedah guidebook ke lomba. Tahapan yang namanya sudah ada
  /// hanya diberi tanggal; yang belum ada ditambahkan. Persyaratan dan berkas
  /// wajib menjadi to-do yang selesai saat dilampiri.
  Future<void> applyImport({
    required String cardId,
    required String teamId,
    required GuidebookImport data,
    bool replaceStages = false,
  }) async {
    final userId = _requireUser();
    final now = nowIso();
    await db.writeTransaction((tx) async {
      final card = await tx.get('SELECT * FROM cards WHERE id = ?', [cardId]);
      String? keep(Object? current, String? incoming) {
        final c = current as String?;
        if (c != null && c.trim().isNotEmpty) return c;
        return incoming;
      }

      await tx.execute('''
        UPDATE cards SET organizer = ?, guidebook_url = ?, main_idea = ?, criteria_table = ?, prizes_table = ?,
                         updated_by = ?, updated_at = ?
        WHERE id = ?
      ''', [
        keep(card['organizer'], data.organizer),
        keep(card['guidebook_url'], data.guidebookUrl),
        keep(card['main_idea'], data.theme),
        data.criteria.isEmpty ? card['criteria_table'] : encodeCriteria(data.criteria),
        data.prizes.isEmpty ? card['prizes_table'] : encodePrizes(data.prizes),
        userId, now, cardId,
      ]);

      final stageIds = <String, String>{};
      if (data.stages.isNotEmpty) {
        if (replaceStages) {
          await tx.execute('UPDATE tasks SET stage_id = NULL WHERE card_id = ?', [cardId]);
          await tx.execute('DELETE FROM card_stages WHERE card_id = ?', [cardId]);
        }
        final existing = await tx.getAll('SELECT id, title FROM card_stages WHERE card_id = ?', [cardId]);
        var position = (await tx.get('SELECT COALESCE(MAX(position), -1) + 1 AS p FROM card_stages WHERE card_id = ?', [cardId]))['p'] as int? ?? 0;
        for (final s in data.stages) {
          final due = s.due?.toUtc().toIso8601String();
          final start = s.start?.toUtc().toIso8601String();
          final match = existing.where((e) => (e['title'] as String? ?? '').toLowerCase() == s.title.toLowerCase());
          final criteria = s.criteria.isEmpty ? null : encodeCriteria(s.criteria);
          if (match.isNotEmpty) {
            final id = match.first['id'] as String;
            stageIds[s.title.toLowerCase()] = id;
            if (due != null) {
              await tx.execute('UPDATE card_stages SET starts_at = ?, due_at = ?, updated_at = ? WHERE id = ?',
                  [start, due, now, id]);
            }
            if (criteria != null) {
              await tx.execute('UPDATE card_stages SET criteria_table = ?, updated_at = ? WHERE id = ?', [criteria, now, id]);
            }
          } else {
            final id = (await tx.get('SELECT uuid() AS id'))['id'] as String;
            stageIds[s.title.toLowerCase()] = id;
            await tx.execute('''
              INSERT INTO card_stages (id, card_id, team_id, title, starts_at, due_at, position, criteria_table, created_at, updated_at)
              VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ''', [id, cardId, teamId, s.title, start, due, position++, criteria, now, now]);
          }
        }
      }

      Future<String?> category(String name) async {
        final row = await tx.getOptional(
            'SELECT id FROM task_categories WHERE card_id = ? AND lower(name) = lower(?) LIMIT 1', [cardId, name]);
        if (row != null) return row['id'] as String;
        final id = (await tx.get('SELECT uuid() AS id'))['id'] as String;
        final pos = (await tx.get('SELECT COALESCE(MAX(position), -1) + 1 AS p FROM task_categories WHERE card_id = ?', [cardId]))['p'];
        await tx.execute('''
          INSERT INTO task_categories (id, card_id, team_id, name, position, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)
        ''', [id, cardId, teamId, name, pos, now, now]);
        return id;
      }

      Future<void> addRequirements(List<String> titles, String categoryName, {String? stageId}) async {
        if (titles.isEmpty) return;
        final categoryId = await category(categoryName);
        final existing = (await tx.getAll('SELECT title FROM tasks WHERE card_id = ? AND deleted_at IS NULL', [cardId]))
            .map((r) => (r['title'] as String? ?? '').toLowerCase())
            .toSet();
        for (final title in titles) {
          if (existing.contains(title.toLowerCase())) continue;
          await tx.execute('''
            INSERT INTO tasks (id, card_id, team_id, category_id, stage_id, title, requires_attachment, created_by, updated_by, created_at, updated_at)
            VALUES (uuid(), ?, ?, ?, ?, ?, 1, ?, ?, ?, ?)
          ''', [cardId, teamId, categoryId, stageId, title.length > 200 ? title.substring(0, 200) : title, userId, userId, now, now]);
        }
      }

      await addRequirements(data.requirements, 'Administrasi');
      await addRequirements(data.deliverables, 'Berkas wajib');
      // Berkas wajib per tahap: tertaut ke tahapnya supaya cek kesiapan dan
      // fokus To-do mengikuti tahap.
      for (final st in data.stages) {
        await addRequirements(st.deliverables, 'Berkas wajib', stageId: stageIds[st.title.toLowerCase()]);
      }

      if (data.notes.isNotEmpty) {
        final body = 'Catatan penting dari guidebook:\n${data.notes.map((n) => '• $n').join('\n')}';
        await tx.execute('''
          INSERT INTO notes (id, card_id, team_id, kind, body, author_id, created_at, updated_at)
          VALUES (uuid(), ?, ?, 'catatan', ?, ?, ?, ?)
        ''', [cardId, teamId, body.length > 10000 ? body.substring(0, 10000) : body, userId, now, now]);
      }
    });
  }

  /// Menugaskan semua tugas yang belum ada PJ di satu kategori ke satu orang.
  Future<void> assignCategory({required String cardId, required String categoryId, required String userId}) => db.execute('''
        UPDATE tasks SET assignee_id = ?, updated_by = ?, updated_at = ?
        WHERE card_id = ? AND category_id = ? AND assignee_id IS NULL AND deleted_at IS NULL AND done_at IS NULL
      ''', [userId, currentUserId, nowIso(), cardId, categoryId]);
}

int asIntValue(Object? v) => v is int ? v : (v is num ? v.toInt() : (v == true ? 1 : 0));

// ---------------------------------------------------------------------------
// Beranda: aktivitas terbaru dan tugas tanpa PJ
// ---------------------------------------------------------------------------

class ActivityRepository {
  /// Catatan, tugas selesai, dan berkas baru dari semua lomba yang terlihat.
  Stream<Rows> watchRecent({int days = 4, int limit = 8}) {
    final since = DateTime.now().toUtc().subtract(Duration(days: days)).toIso8601String();
    return _watch('''
      SELECT * FROM (
        SELECT 'catatan' AS type, n.id, n.card_id, c.title AS card_title, n.kind AS sub,
               substr(n.body, 1, 140) AS text, p.display_name AS who, n.author_id AS who_id, n.created_at AS at
        FROM notes n JOIN cards c ON c.id = n.card_id LEFT JOIN profiles p ON p.id = n.author_id
        WHERE n.deleted_at IS NULL AND c.deleted_at IS NULL AND julianday(n.created_at) >= julianday(?1)
        UNION ALL
        SELECT 'selesai', t.id, t.card_id, c.title, NULL, t.title, p.display_name, t.done_by, t.done_at
        FROM tasks t JOIN cards c ON c.id = t.card_id LEFT JOIN profiles p ON p.id = t.done_by
        WHERE t.deleted_at IS NULL AND t.done_at IS NOT NULL AND c.deleted_at IS NULL AND julianday(t.done_at) >= julianday(?1)
        UNION ALL
        SELECT 'berkas', f.id, f.card_id, c.title, f.kind, f.title, p.display_name, f.uploaded_by, f.created_at
        FROM files f JOIN cards c ON c.id = f.card_id LEFT JOIN profiles p ON p.id = f.uploaded_by
        WHERE f.deleted_at IS NULL AND c.deleted_at IS NULL AND julianday(f.created_at) >= julianday(?1)
      )
      ORDER BY julianday(at) DESC
      LIMIT ?2
    ''', [since, limit]);
  }

  /// Riwayat untuk layar Aktivitas (lonceng di Hari ini): apa yang dilakukan
  /// orang lain dan menyangkut aku, dari data yang sudah tersinkron (jalan offline).
  /// Jenis: ditugaskan, disebut, review, catatan, selesai, berkas.
  Stream<Rows> watchFeed({int days = 14, int limit = 80}) {
    final since = DateTime.now().toUtc().subtract(Duration(days: days)).toIso8601String();
    return _watch('''
      SELECT * FROM (
        SELECT 'ditugaskan' AS type, t.id, t.card_id, c.title AS card_title, NULL AS sub, t.title AS text,
               p.display_name AS who, COALESCE(t.updated_by, t.created_by) AS who_id, t.updated_at AS at
        FROM tasks t JOIN cards c ON c.id = t.card_id
        LEFT JOIN profiles p ON p.id = COALESCE(t.updated_by, t.created_by)
        WHERE t.assignee_id = ?2 AND COALESCE(t.updated_by, t.created_by) != ?2
          AND t.done_at IS NULL AND t.deleted_at IS NULL AND c.deleted_at IS NULL
          AND julianday(t.updated_at) >= julianday(?1)
        UNION ALL
        SELECT CASE WHEN n.mentions LIKE '%' || ?2 || '%' THEN 'disebut' ELSE 'catatan' END,
               n.id, n.card_id, c.title, n.kind, substr(n.body, 1, 160), p.display_name, n.author_id, n.created_at
        FROM notes n JOIN cards c ON c.id = n.card_id LEFT JOIN profiles p ON p.id = n.author_id
        WHERE n.author_id != ?2 AND n.deleted_at IS NULL AND c.deleted_at IS NULL
          AND julianday(n.created_at) >= julianday(?1)
        UNION ALL
        SELECT 'review', t.id, t.card_id, c.title, NULL, t.title, p.display_name, t.review_requested_by, t.review_requested_at
        FROM tasks t JOIN cards c ON c.id = t.card_id
        JOIN card_access a ON a.card_id = t.card_id AND a.user_id = ?2 AND a.role = 'pembimbing'
        LEFT JOIN profiles p ON p.id = t.review_requested_by
        WHERE t.review_requested_at IS NOT NULL AND t.review_requested_by != ?2
          AND t.deleted_at IS NULL AND c.deleted_at IS NULL
          AND julianday(t.review_requested_at) >= julianday(?1)
        UNION ALL
        SELECT 'selesai', t.id, t.card_id, c.title, NULL, t.title, p.display_name, t.done_by, t.done_at
        FROM tasks t JOIN cards c ON c.id = t.card_id LEFT JOIN profiles p ON p.id = t.done_by
        WHERE t.done_at IS NOT NULL AND t.done_by != ?2 AND t.deleted_at IS NULL AND c.deleted_at IS NULL
          AND julianday(t.done_at) >= julianday(?1)
        UNION ALL
        SELECT 'berkas', f.id, f.card_id, c.title, f.kind, f.title, p.display_name, f.uploaded_by, f.created_at
        FROM files f JOIN cards c ON c.id = f.card_id LEFT JOIN profiles p ON p.id = f.uploaded_by
        WHERE f.uploaded_by != ?2 AND f.deleted_at IS NULL AND c.deleted_at IS NULL
          AND julianday(f.created_at) >= julianday(?1)
      )
      ORDER BY julianday(at) DESC
      LIMIT ?3
    ''', [since, currentUserId, limit]);
  }

  /// Lomba aktif di tim yang kuketuai yang masih punya tugas tanpa PJ
  /// (membagi tugas biasanya tugas ketua).
  Stream<Rows> watchUnassigned() => _watch('''
    SELECT c.id, c.title, COUNT(*) AS n
    FROM tasks t
    JOIN cards c ON c.id = t.card_id
    JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ? AND m.status = 'aktif' AND m.role = 'ketua'
    WHERE t.assignee_id IS NULL AND t.done_at IS NULL AND t.deleted_at IS NULL
      AND c.deleted_at IS NULL AND c.archived_at IS NULL AND c.status != 'selesai'
    GROUP BY c.id, c.title
    ORDER BY n DESC
  ''', [currentUserId]);

  /// Keputusan di semua lomba satu tim, terbaru dulu.
  Stream<Rows> watchTeamDecisions(String teamId) => _watch('''
    SELECT n.id, n.body, n.created_at, n.pinned_at, n.card_id, c.title AS card_title, p.display_name AS author_name
    FROM notes n
    JOIN cards c ON c.id = n.card_id
    LEFT JOIN profiles p ON p.id = n.author_id
    WHERE n.team_id = ? AND n.kind = 'keputusan' AND n.deleted_at IS NULL AND c.deleted_at IS NULL
    ORDER BY n.created_at DESC
  ''', [teamId]);
}

// ---------------------------------------------------------------------------
// Pencarian offline
// ---------------------------------------------------------------------------

class SearchRepository {
  Future<Rows> search(String query) async {
    final q = query.trim();
    if (q.length < 2) return [];
    final like = '%${q.replaceAll('%', '').replaceAll('_', '')}%';
    final rows = await db.getAll('''
      SELECT * FROM (
        SELECT 'lomba' AS type, c.id AS id, c.id AS card_id, c.title AS title, COALESCE(c.organizer, '') AS detail, c.updated_at AS at
        FROM cards c WHERE c.deleted_at IS NULL AND (c.title LIKE ?1 OR c.organizer LIKE ?1)
        UNION ALL
        SELECT 'tugas', t.id, t.card_id, t.title, c.title, t.updated_at
        FROM tasks t JOIN cards c ON c.id = t.card_id
        WHERE t.deleted_at IS NULL AND c.deleted_at IS NULL AND t.title LIKE ?1
        UNION ALL
        SELECT 'catatan', n.id, n.card_id, substr(n.body, 1, 160), c.title, n.created_at
        FROM notes n JOIN cards c ON c.id = n.card_id
        WHERE n.deleted_at IS NULL AND c.deleted_at IS NULL AND n.body LIKE ?1
        UNION ALL
        SELECT 'berkas', f.id, f.card_id, f.title, c.title, f.created_at
        FROM files f JOIN cards c ON c.id = f.card_id
        WHERE f.deleted_at IS NULL AND c.deleted_at IS NULL AND f.title LIKE ?1
        UNION ALL
        SELECT 'folder', d.id, d.card_id, d.name, c.title, d.updated_at
        FROM file_folders d JOIN cards c ON c.id = d.card_id
        WHERE c.deleted_at IS NULL AND d.name LIKE ?1
      )
      ORDER BY julianday(at) DESC
      LIMIT 60
    ''', [like]);
    return rows.map((r) => Map<String, dynamic>.of(r)).toList();
  }
}

// ---------------------------------------------------------------------------
// Timeline (Gantt dan kalender)
// ---------------------------------------------------------------------------

class TimelineRepository {
  /// Tahap dan tugas bertanggal. [cardId] null = semua lomba aktif
  /// (tahapnya) ditambah tugasku.
  Stream<Rows> watch({String? cardId}) => _watch('''
    SELECT * FROM (
      SELECT 'tahap' AS type, s.id, s.card_id, c.title AS card_title, s.title, s.starts_at, s.due_at,
             NULL AS done_at, s.outcome, NULL AS assignee_name, NULL AS assignee_id, s.position AS position, s.created_at
      FROM card_stages s JOIN cards c ON c.id = s.card_id
      WHERE c.deleted_at IS NULL AND s.due_at IS NOT NULL
        AND (?1 IS NOT NULL OR (c.archived_at IS NULL AND c.status != 'selesai'))
        AND (?1 IS NULL OR s.card_id = ?1)
      UNION ALL
      SELECT 'tugas', t.id, t.card_id, c.title, t.title, t.starts_at, t.due_at, t.done_at, NULL, p.display_name, t.assignee_id,
             0, t.created_at
      FROM tasks t JOIN cards c ON c.id = t.card_id LEFT JOIN profiles p ON p.id = t.assignee_id
      WHERE t.deleted_at IS NULL AND c.deleted_at IS NULL AND t.due_at IS NOT NULL
        AND ((?1 IS NOT NULL AND t.card_id = ?1) OR (?1 IS NULL AND t.assignee_id = ?2 AND c.archived_at IS NULL))
    )
    ORDER BY julianday(due_at), type DESC
  ''', [cardId, currentUserId]);
}

// ---------------------------------------------------------------------------
// Recap
// ---------------------------------------------------------------------------

class RecapRepository {
  /// Bahan recap paspor satu lomba: cap per tahap, halaman data, foto
  /// dokumentasi, keputusan yang disematkan, hari tersibuk, dan kontribusi.
  Future<Map<String, dynamic>> lomba(String cardId) async {
    final card = Map<String, dynamic>.of(await db.get('''
      SELECT c.*, t.name AS team_name, t.logo_data AS team_logo FROM cards c LEFT JOIN teams t ON t.id = c.team_id WHERE c.id = ?
    ''', [cardId]));
    final stages = await db.getAll('''
      SELECT id, title, starts_at, due_at, outcome, updated_at FROM card_stages
      WHERE card_id = ? ORDER BY position, due_at
    ''', [cardId]);
    final counts = await db.get('''
      SELECT
        (SELECT COUNT(*) FROM tasks WHERE card_id = ?1 AND deleted_at IS NULL) AS task_total,
        (SELECT COUNT(*) FROM tasks WHERE card_id = ?1 AND deleted_at IS NULL AND done_at IS NOT NULL) AS task_done,
        (SELECT COUNT(*) FROM notes WHERE card_id = ?1 AND deleted_at IS NULL AND kind = 'catatan') AS notes,
        (SELECT COUNT(*) FROM notes WHERE card_id = ?1 AND deleted_at IS NULL AND kind = 'keputusan') AS decisions,
        (SELECT COUNT(*) FROM notes WHERE card_id = ?1 AND deleted_at IS NULL AND kind IN ('masukan', 'komentar')) AS feedback,
        (SELECT COUNT(*) FROM files WHERE card_id = ?1 AND deleted_at IS NULL) AS files,
        (SELECT COUNT(*) FROM files WHERE card_id = ?1 AND deleted_at IS NULL AND mime_type LIKE 'image/%') AS photos,
        (SELECT MAX(done_at) FROM tasks WHERE card_id = ?1 AND deleted_at IS NULL) AS last_done
    ''', [cardId]);
    final people = await db.getAll('''
      SELECT t.done_by AS id, COALESCE(p.display_name, 'Anggota') AS name, COUNT(*) AS n
      FROM tasks t LEFT JOIN profiles p ON p.id = t.done_by
      WHERE t.card_id = ? AND t.deleted_at IS NULL AND t.done_at IS NOT NULL AND t.done_by IS NOT NULL
      GROUP BY t.done_by ORDER BY n DESC LIMIT 5
    ''', [cardId]);
    final members = await db.getAll('''
      SELECT COALESCE(p.display_name, 'Anggota') AS name, m.role FROM team_members m
      LEFT JOIN profiles p ON p.id = m.user_id
      WHERE m.team_id = ? AND m.status = 'aktif'
      ORDER BY m.role = 'ketua' DESC, m.joined_at LIMIT 8
    ''', [card['team_id']]);
    final decision = await db.getOptional('''
      SELECT n.body, n.created_at, n.pinned_at, COALESCE(p.display_name, 'Anggota') AS author
      FROM notes n LEFT JOIN profiles p ON p.id = n.author_id
      WHERE n.card_id = ? AND n.kind = 'keputusan' AND n.deleted_at IS NULL
      ORDER BY n.pinned_at IS NULL, n.created_at DESC LIMIT 1
    ''', [cardId]);
    final photos = await db.getAll('''
      SELECT thumb_data, title, created_at FROM files
      WHERE card_id = ? AND deleted_at IS NULL AND thumb_data IS NOT NULL
      ORDER BY category = 'dokumentasi' DESC, created_at DESC LIMIT 3
    ''', [cardId]);
    final busiest = await db.getOptional('''
      SELECT date(done_at, 'localtime') AS d, COUNT(*) AS n FROM tasks
      WHERE card_id = ? AND deleted_at IS NULL AND done_at IS NOT NULL
      GROUP BY d ORDER BY n DESC, d DESC LIMIT 1
    ''', [cardId]);
    return {
      ...card,
      ...Map<String, dynamic>.of(counts),
      'stages': stages.map((r) => Map<String, dynamic>.of(r)).toList(),
      'people': people.map((r) => Map<String, dynamic>.of(r)).toList(),
      'members': members.map((r) => Map<String, dynamic>.of(r)).toList(),
      'decision': decision?['body'],
      'decision_at': decision?['created_at'],
      'decision_by': decision?['author'],
      'decision_pinned': decision?['pinned_at'] != null,
      'photo_list': photos.map((r) => Map<String, dynamic>.of(r)).toList(),
      'busiest_day': busiest?['d'],
      'busiest_n': busiest?['n'],
    };
  }

  /// Tahun yang punya lomba (untuk pilihan recap tahunan).
  Future<List<int>> years() async {
    final rows = await db.getAll('''
      SELECT DISTINCT CAST(strftime('%Y', c.created_at) AS INTEGER) AS y
      FROM cards c JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ? AND m.status = 'aktif'
      WHERE c.deleted_at IS NULL ORDER BY y DESC
    ''', [currentUserId]);
    return rows.map((r) => (r['y'] as num? ?? 0).toInt()).where((y) => y > 2000).toList();
  }

  Future<Map<String, dynamic>> year(int year) async {
    final me = currentUserId;
    final start = DateTime.utc(year).toIso8601String();
    final end = DateTime.utc(year + 1).toIso8601String();
    final lomba = await db.getAll('''
      SELECT c.id, c.title, c.kind, c.status, c.result, c.result_rank, c.organizer, c.created_at, c.updated_at
      FROM cards c JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ?1 AND m.status = 'aktif'
      WHERE c.deleted_at IS NULL AND julianday(c.created_at) >= julianday(?2) AND julianday(c.created_at) < julianday(?3)
      ORDER BY c.created_at
    ''', [me, start, end]);
    final months = await db.getAll('''
      SELECT CAST(strftime('%m', done_at) AS INTEGER) AS m, COUNT(*) AS n
      FROM tasks WHERE done_by = ?1 AND deleted_at IS NULL AND done_at IS NOT NULL
        AND julianday(done_at) >= julianday(?2) AND julianday(done_at) < julianday(?3)
      GROUP BY m
    ''', [me, start, end]);
    final mates = await db.getAll('''
      SELECT t.done_by AS id, COALESCE(p.display_name, 'Anggota') AS name, COUNT(*) AS n
      FROM tasks t
      JOIN cards c ON c.id = t.card_id
      JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ?1 AND m.status = 'aktif'
      LEFT JOIN profiles p ON p.id = t.done_by
      WHERE t.deleted_at IS NULL AND t.done_at IS NOT NULL AND t.done_by IS NOT NULL AND t.done_by != ?1
        AND julianday(t.done_at) >= julianday(?2) AND julianday(t.done_at) < julianday(?3)
      GROUP BY t.done_by ORDER BY n DESC LIMIT 3
    ''', [me, start, end]);
    final stats = await db.get('''
      SELECT
        (SELECT COUNT(*) FROM card_stages s JOIN cards c ON c.id = s.card_id
          JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ?1 AND m.status = 'aktif'
          WHERE s.outcome = 'lolos' AND c.deleted_at IS NULL
            AND julianday(s.updated_at) >= julianday(?2) AND julianday(s.updated_at) < julianday(?3)) AS stages_passed,
        (SELECT COUNT(*) FROM notes n WHERE n.author_id = ?1 AND n.deleted_at IS NULL
            AND julianday(n.created_at) >= julianday(?2) AND julianday(n.created_at) < julianday(?3)) AS my_notes,
        (SELECT display_name FROM profiles WHERE id = ?1) AS my_name
    ''', [me, start, end]);
    final photos = await db.getAll('''
      SELECT f.thumb_data, f.title, c.title AS lomba FROM files f
      JOIN cards c ON c.id = f.card_id
      JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ?1 AND m.status = 'aktif'
      WHERE f.deleted_at IS NULL AND f.thumb_data IS NOT NULL AND c.deleted_at IS NULL
        AND julianday(f.created_at) >= julianday(?2) AND julianday(f.created_at) < julianday(?3)
      ORDER BY f.category = 'dokumentasi' DESC, f.created_at DESC LIMIT 2
    ''', [me, start, end]);
    final perMonth = List<int>.filled(12, 0);
    for (final r in months) {
      final m = (r['m'] as num? ?? 0).toInt();
      if (m >= 1 && m <= 12) perMonth[m - 1] = (r['n'] as num? ?? 0).toInt();
    }
    return {
      'year': year,
      'lomba': lomba.map((r) => Map<String, dynamic>.of(r)).toList(),
      'per_month': perMonth,
      'mates': mates.map((r) => Map<String, dynamic>.of(r)).toList(),
      'photo_list': photos.map((r) => Map<String, dynamic>.of(r)).toList(),
      ...Map<String, dynamic>.of(stats),
    };
  }
}

// ---------------------------------------------------------------------------
// Profil anggota
// ---------------------------------------------------------------------------

/// Beban kerja satu anggota di satu tim.
class Workload {
  const Workload({
    required this.userId,
    required this.name,
    required this.open,
    required this.overdue,
    required this.thisWeek,
    required this.done,
  });

  final String userId;
  final String? name;

  /// Tugas aktif (belum selesai) di lomba yang masih berjalan.
  final int open;
  final int overdue;

  /// Tenggat dalam 7 hari ke depan.
  final int thisWeek;
  final int done;
}

class PeopleRepository {
  /// Beban kerja anggota aktif tim, terbanyak di atas.
  Stream<List<Workload>> watchWorkload(String teamId) => _watch('''
    SELECT m.user_id, p.display_name,
           (SELECT group_concat(COALESCE(t.due_at, '-'), '|') FROM tasks t JOIN cards c ON c.id = t.card_id
             WHERE t.assignee_id = m.user_id AND c.team_id = m.team_id AND t.done_at IS NULL AND t.deleted_at IS NULL
               AND c.deleted_at IS NULL AND c.archived_at IS NULL AND c.status != 'selesai') AS dues,
           (SELECT COUNT(*) FROM tasks t JOIN cards c ON c.id = t.card_id
             WHERE t.assignee_id = m.user_id AND c.team_id = m.team_id AND t.done_at IS NOT NULL
               AND t.deleted_at IS NULL AND c.deleted_at IS NULL) AS done_tasks
    FROM team_members m
    LEFT JOIN profiles p ON p.id = m.user_id
    WHERE m.team_id = ? AND m.status = 'aktif'
  ''', [teamId]).map((rows) {
        final now = DateTime.now();
        final week = now.add(const Duration(days: 7));
        final out = <Workload>[];
        for (final r in rows) {
          final dues = (r['dues'] as String?)?.split('|') ?? const <String>[];
          var overdue = 0;
          var soon = 0;
          for (final d in dues) {
            final t = parseTime(d);
            if (t == null) continue;
            if (t.isBefore(now)) {
              overdue++;
            } else if (t.isBefore(week)) {
              soon++;
            }
          }
          out.add(Workload(
            userId: r['user_id'] as String,
            name: r['display_name'] as String?,
            open: dues.length,
            overdue: overdue,
            thisWeek: soon,
            done: asIntValue(r['done_tasks']),
          ));
        }
        out.sort((a, b) => b.open != a.open ? b.open.compareTo(a.open) : (a.name ?? '').compareTo(b.name ?? ''));
        return out;
      });

  Stream<Map<String, dynamic>?> watchMember(String userId, String? teamId) => _watch('''
    SELECT p.id, p.display_name, p.avatar_url,
           (SELECT role FROM team_members WHERE team_id = ?2 AND user_id = ?1 AND status = 'aktif') AS team_role,
           (SELECT COUNT(*) FROM tasks t JOIN cards c ON c.id = t.card_id
             WHERE t.assignee_id = ?1 AND t.done_at IS NULL AND t.deleted_at IS NULL
               AND c.deleted_at IS NULL AND c.archived_at IS NULL AND (?2 IS NULL OR c.team_id = ?2)) AS open_tasks,
           (SELECT COUNT(*) FROM tasks t JOIN cards c ON c.id = t.card_id
             WHERE t.done_by = ?1 AND t.deleted_at IS NULL AND c.deleted_at IS NULL
               AND (?2 IS NULL OR c.team_id = ?2)) AS done_tasks,
           (SELECT COUNT(DISTINCT t.card_id) FROM tasks t JOIN cards c ON c.id = t.card_id
             WHERE (t.assignee_id = ?1 OR t.done_by = ?1) AND t.deleted_at IS NULL AND c.deleted_at IS NULL
               AND (?2 IS NULL OR c.team_id = ?2)) AS lomba_count
    FROM profiles p WHERE p.id = ?1
  ''', [userId, teamId]).map((r) => r.isEmpty ? null : r.first);

  /// Lomba juara/finalis tempat orang ini pernah memegang tugas.
  Stream<Rows> watchMemberWins(String userId, String? teamId) => _watch('''
    SELECT DISTINCT c.id, c.title, c.result, c.result_rank
    FROM cards c JOIN tasks t ON t.card_id = c.id
    WHERE (t.assignee_id = ?1 OR t.done_by = ?1) AND c.deleted_at IS NULL
      AND c.result IN ('juara', 'finalis') AND (?2 IS NULL OR c.team_id = ?2)
    ORDER BY c.updated_at DESC
  ''', [userId, teamId]);
}

/// Hapus akun: data tim tetap ada atas nama "Pengguna terhapus", akun login
/// dihapus oleh Edge Function "hapus-akun" (wajib online).
Future<void> deleteMyAccount() async {
  await supabase.functions.invoke('hapus-akun', body: const {'konfirmasi': true});
}

final folderRepo = FolderRepository();
final lombaExtras = LombaExtras();
final activityRepo = ActivityRepository();
final searchRepo = SearchRepository();
final timelineRepo = TimelineRepository();
final recapRepo = RecapRepository();
final peopleRepo = PeopleRepository();

// ---------------------------------------------------------------------------
// Cek kesiapan: persyaratan tanpa lampiran
// ---------------------------------------------------------------------------

/// Persyaratan (tugas wajib lampiran) yang belum selesai dan belum ada berkasnya.
class ReadinessItem {
  const ReadinessItem({
    required this.taskId,
    required this.title,
    required this.cardId,
    required this.cardTitle,
    required this.teamId,
    this.assigneeId,
    this.assigneeName,
    this.deadline,
  });

  final String taskId;
  final String title;
  final String cardId;
  final String cardTitle;
  final String teamId;
  final String? assigneeId;
  final String? assigneeName;

  /// Tenggat tugas, deadline tahapnya, atau tahap terdekat lomba.
  final DateTime? deadline;
}

class ReadinessRepository {
  static const _sql = '''
    SELECT t.id, t.title, t.card_id, t.team_id, t.assignee_id, p.display_name AS assignee_name,
           c.title AS card_title, t.due_at, st.due_at AS stage_due,
           (SELECT group_concat(s2.due_at, '|') FROM card_stages s2
             WHERE s2.card_id = t.card_id AND s2.outcome IS NULL AND s2.due_at IS NOT NULL) AS stage_dues
    FROM tasks t
    JOIN cards c ON c.id = t.card_id
    LEFT JOIN card_stages st ON st.id = t.stage_id
    LEFT JOIN profiles p ON p.id = t.assignee_id
    WHERE t.requires_attachment = 1 AND t.done_at IS NULL AND t.deleted_at IS NULL
      AND NOT EXISTS (SELECT 1 FROM files f WHERE f.task_id = t.id AND f.deleted_at IS NULL)
      AND c.archived_at IS NULL AND c.deleted_at IS NULL AND c.status != 'selesai'
  ''';

  static List<ReadinessItem> _items(Rows rows) {
    final out = <ReadinessItem>[];
    for (final r in rows) {
      final dues = ((r['stage_dues'] as String?) ?? '').split('|').map(parseTime).whereType<DateTime>();
      out.add(ReadinessItem(
        taskId: r['id'] as String,
        title: r['title'] as String? ?? 'Persyaratan',
        cardId: r['card_id'] as String,
        cardTitle: r['card_title'] as String? ?? 'Lomba',
        teamId: r['team_id'] as String,
        assigneeId: r['assignee_id'] as String?,
        assigneeName: r['assignee_name'] as String?,
        deadline: effectiveDeadline(taskDue: parseTime(r['due_at']), stageDue: parseTime(r['stage_due']), cardStageDues: dues),
      ));
    }
    out.sort((a, b) => (a.deadline ?? DateTime(9999)).compareTo(b.deadline ?? DateTime(9999)));
    return out;
  }

  Stream<List<ReadinessItem>> watchCard(String cardId) => _watch('$_sql AND t.card_id = ?', [cardId]).map(_items);

  /// Untuk pengingat di HP ini: persyaratan yang aku pegang, ditambah yang
  /// belum ada PJ di tim yang aku ketuai.
  Future<List<ReadinessItem>> mine() async {
    final rows = await db.getAll('''
      $_sql AND (t.assignee_id = ?1 OR (t.assignee_id IS NULL AND EXISTS (
        SELECT 1 FROM team_members m WHERE m.team_id = t.team_id AND m.user_id = ?1
          AND m.status = 'aktif' AND m.role = 'ketua')))
    ''', [currentUserId]);
    return _items(rows.map((r) => Map<String, dynamic>.of(r)).toList());
  }
}

final readinessRepo = ReadinessRepository();

/// Pesan WA "cek kesiapan" berisi persyaratan yang belum ada berkasnya per PJ.
String readinessMessage(String lomba, List<ReadinessItem> items) {
  final lines = <String>['Cek kesiapan $lomba:'];
  for (final i in items) {
    final when = i.deadline == null ? '' : ' (deadline ${formatDate(i.deadline)})';
    lines.add('- ${i.title}$when · ${i.assigneeName ?? 'belum ada PJ'}');
  }
  lines.add('Lampirkan berkasnya di app Hihu Lomba ya.');
  return lines.join('\n');
}

// ---------------------------------------------------------------------------
// Template lomba milik tim
// ---------------------------------------------------------------------------

class TemplateRepository {
  /// Template semua timku, terbaru di atas.
  Stream<Rows> watchMine() => _watch('''
    SELECT tt.id, tt.team_id, tt.name, tt.kind, tt.data, tt.created_by, tt.updated_at, t.name AS team_name
    FROM team_templates tt JOIN teams t ON t.id = tt.team_id
    ORDER BY tt.updated_at DESC
  ''');

  Stream<Rows> watchTeam(String teamId) => _watch(
      'SELECT id, team_id, name, kind, data, created_by, updated_at FROM team_templates WHERE team_id = ? ORDER BY name COLLATE NOCASE',
      [teamId]);

  static TeamTemplateData? parse(Map<String, dynamic> row) {
    try {
      return TeamTemplateData.fromJson(jsonDecode(row['data'] as String? ?? ''));
    } catch (_) {
      return null;
    }
  }

  /// Menyimpan struktur lomba [cardId] sebagai template timnya.
  Future<void> saveFromCard(String cardId, String name) async {
    final userId = _requireUser();
    final card = await db.get('SELECT * FROM cards WHERE id = ?', [cardId]);
    final categories = await db.getAll(
        'SELECT id, name FROM task_categories WHERE card_id = ? ORDER BY position', [cardId]);
    final categoryNames = {for (final c in categories) c['id'] as String: c['name'] as String? ?? 'Lainnya'};
    final stages = await db.getAll('SELECT title FROM card_stages WHERE card_id = ? ORDER BY position', [cardId]);
    final tasks = await db.getAll(
        'SELECT title, category_id, requires_attachment FROM tasks WHERE card_id = ? AND deleted_at IS NULL ORDER BY created_at',
        [cardId]);
    final folders = await db.getAll('SELECT id, parent_id, name, position FROM file_folders WHERE card_id = ? ORDER BY position', [cardId]);
    final byId = {for (final f in folders) f['id'] as String: f};
    String path(Map<String, dynamic> f, [int guard = 0]) {
      final parent = byId[f['parent_id']];
      final name = (f['name'] as String? ?? 'Folder').replaceAll('/', '-');
      return parent == null || guard > 12 ? name : '${path(parent, guard + 1)}/$name';
    }

    final data = TeamTemplateData(
      kind: card['kind'] as String? ?? 'lainnya',
      structure: CardTemplate(
        categories: [for (final c in categories) c['name'] as String? ?? 'Lainnya'],
        stages: [for (final st in stages) st['title'] as String? ?? 'Tahap'],
        tasks: [
          for (final t in tasks)
            TemplateTask(t['title'] as String? ?? 'Tugas', categoryNames[t['category_id']] ?? adminCategory,
                attachment: asIntValue(t['requires_attachment']) == 1),
        ],
        folders: [for (final f in folders) path(Map<String, dynamic>.of(f))],
      ),
      fields: {
        for (final key in TeamTemplateData.copiedFields)
          if ((card[key] as String? ?? '').isNotEmpty) key: card[key] as String,
      },
    );
    var json = jsonEncode(data.toJson());
    if (json.length > 60000) {
      // Tabel kriteria/hadiah yang sangat panjang tidak ikut.
      json = jsonEncode(TeamTemplateData(kind: data.kind, structure: data.structure).toJson());
    }
    final now = nowIso();
    await db.execute('''
      INSERT INTO team_templates (id, team_id, name, kind, data, created_by, created_at, updated_at)
      VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?)
    ''', [card['team_id'], name.trim(), data.kind, json, userId, now, now]);
  }

  Future<void> rename(String id, String name) =>
      db.execute('UPDATE team_templates SET name = ?, updated_at = ? WHERE id = ?', [name.trim(), nowIso(), id]);

  Future<void> delete(String id) => db.execute('DELETE FROM team_templates WHERE id = ?', [id]);
}

final templateRepo = TemplateRepository();

// ---------------------------------------------------------------------------
// Data ekspor PDF (LPJ/SKPI, proposal bantuan dana)
// ---------------------------------------------------------------------------

class ReportRepository {
  /// Semua data lomba yang dibutuhkan laporan, dibaca dari HP (jalan offline).
  /// Lomba yang sudah ada hasilnya dari semua timku, untuk portofolio prestasi.
  Future<Rows> portfolio() async => (await db.getAll('''
    SELECT c.id, c.title, c.organizer, c.kind, c.result, c.result_rank, c.status, c.report_meta, c.updated_at,
           t.name AS team_name, m.role,
           (SELECT MAX(s.due_at) FROM card_stages s WHERE s.card_id = c.id) AS last_due
    FROM cards c
    JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ?
    LEFT JOIN teams t ON t.id = c.team_id
    WHERE c.deleted_at IS NULL AND (c.status = 'selesai' OR c.result IS NOT NULL)
    ORDER BY COALESCE(last_due, c.updated_at) DESC
  ''', [currentUserId])).map((r) => Map<String, dynamic>.of(r)).toList();

  /// Kop dan penanda tangan bawaan tim (khusus ketua; aturan yang sama ada di server).
  Future<void> setTeamReport(String teamId, {String? institutionName, String? institutionLogo, List<Signer>? signers,
      bool clearLogo = false}) async {
    final fields = <String, Object?>{
      if (institutionName != null) 'institution_name': institutionName.trim().isEmpty ? null : institutionName.trim(),
      if (institutionLogo != null || clearLogo) 'institution_logo': clearLogo ? null : institutionLogo,
      if (signers != null) 'report_signers': encodeSigners(signers),
    };
    if (fields.isEmpty) return;
    final sets = fields.keys.map((k) => '$k = ?').join(', ');
    await db.execute('UPDATE teams SET $sets, updated_at = ? WHERE id = ?', [...fields.values, nowIso(), teamId]);
  }

  Future<Map<String, dynamic>> gather(String cardId) async {
    Rows all(Iterable<Map<String, dynamic>> r) => r.map((x) => Map<String, dynamic>.of(x)).toList();
    final card = Map<String, dynamic>.of(await db.get('''
      SELECT c.*, t.name AS team_name, t.logo_data AS team_logo, t.institution_name, t.institution_logo,
             t.report_signers AS team_signers,
             EXISTS (SELECT 1 FROM team_members m WHERE m.team_id = c.team_id AND m.user_id = ?2
                       AND m.status = 'aktif' AND m.role = 'ketua') AS i_lead
      FROM cards c LEFT JOIN teams t ON t.id = c.team_id WHERE c.id = ?1
    ''', [cardId, currentUserId]));
    final members = all(await db.getAll('''
      SELECT m.user_id AS id, p.display_name, m.role,
             EXISTS (SELECT 1 FROM card_participants cp WHERE cp.card_id = ?1 AND cp.user_id = m.user_id) AS ikut
      FROM team_members m LEFT JOIN profiles p ON p.id = m.user_id
      WHERE m.team_id = ?2 AND m.status = 'aktif'
      ORDER BY m.role = 'ketua' DESC, p.display_name COLLATE NOCASE
    ''', [cardId, card['team_id']]));
    final access = all(await db.getAll('''
      SELECT a.user_id AS id, a.role, p.display_name FROM card_access a
      LEFT JOIN profiles p ON p.id = a.user_id WHERE a.card_id = ? ORDER BY p.display_name COLLATE NOCASE
    ''', [cardId]));
    // Peserta lomba = yang ditandai ikut; tanpa tanda, seluruh anggota aktif.
    final ikut = members.where((m) => asIntValue(m['ikut']) == 1).toList();
    final team = [
      ...(ikut.isEmpty ? members : ikut).map((m) => {...m, 'peran': m['role'] == 'ketua' ? 'Ketua tim' : 'Anggota'}),
      ...access.where((a) => a['role'] == 'tamu').map((a) => {...a, 'peran': 'Anggota (luar tim)'}),
    ];
    return {
      'card': card,
      'team': team,
      'advisors': access.where((a) => a['role'] == 'pembimbing').toList(),
      'stages': all(await db.getAll(
          'SELECT title, starts_at, due_at, outcome, goal, criteria_table FROM card_stages WHERE card_id = ? ORDER BY position, due_at',
          [cardId])),
      'categories': all(await db.getAll('''
        SELECT c.name, COUNT(t.id) AS total, SUM(CASE WHEN t.done_at IS NOT NULL THEN 1 ELSE 0 END) AS done
        FROM task_categories c LEFT JOIN tasks t ON t.category_id = c.id AND t.deleted_at IS NULL
        WHERE c.card_id = ? GROUP BY c.id ORDER BY c.position
      ''', [cardId])),
      'requirements': all(await db.getAll(
          'SELECT title, done_at FROM tasks WHERE card_id = ? AND requires_attachment = 1 AND deleted_at IS NULL ORDER BY created_at',
          [cardId])),
      'decisions': all(await db.getAll('''
        SELECT n.body, n.created_at, p.display_name AS author FROM notes n LEFT JOIN profiles p ON p.id = n.author_id
        WHERE n.card_id = ? AND n.kind = 'keputusan' AND n.deleted_at IS NULL ORDER BY n.created_at
      ''', [cardId])),
      'files': all(await db.getAll(
          'SELECT title, kind, url, mime_type FROM files WHERE card_id = ? AND deleted_at IS NULL ORDER BY created_at', [cardId])),
    };
  }
}

final reportRepo = ReportRepository();
