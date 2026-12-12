import 'dart:typed_data';

import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/text_clean.dart';
import '../services/image_tools.dart';
import 'gallery.dart';
import 'kit.dart';
import 'mascot.dart';
import 'parts.dart';
import 'selection.dart';
import 'theme.dart';
import 'widgets.dart';

/// Berkas lomba dalam folder bertingkat (seperti Drive): unggahan (maks.
/// 20 MB, butuh internet), foto yang dikecilkan, atau link. Unggahan bisa
/// disimpan offline per berkas; salinannya dibersihkan saat lomba diarsipkan
/// atau dihapus.

/// Batas yang memicu peringatan berkas offline di HP.
const offlineWarnBytes = 500 * 1024 * 1024;

String formatBytes(num bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
}

IconData _fileIcon(Map<String, dynamic> f) {
  if (f['kind'] == 'link') return Icons.link_rounded;
  final mime = f['mime_type'] as String? ?? '';
  if (mime.startsWith('image/')) return Icons.image_rounded;
  if (mime.contains('pdf')) return Icons.picture_as_pdf_rounded;
  if (mime.contains('sheet') || mime.contains('excel')) return Icons.table_chart_rounded;
  if (mime.contains('presentation') || mime.contains('powerpoint')) return Icons.slideshow_rounded;
  return Icons.description_rounded;
}

// ---------------------------------------------------------------------------
// Ringkasan: folder di akar + berkas lepas
// ---------------------------------------------------------------------------

/// Bagian "Berkas" di Ringkasan lomba.
class FilesSection extends StatelessWidget {
  const FilesSection({super.key, required this.cardId, required this.teamId, required this.readOnly});

  final String cardId;
  final String teamId;
  final bool readOnly;

  void _open(BuildContext context, {String? folderId}) => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => FolderScreen(cardId: cardId, teamId: teamId, folderId: folderId, readOnly: readOnly),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<int>(
      stream: () => folderRepo.watchFileCount(cardId),
      builder: (context, total) => Live<Rows>(
        stream: () => folderRepo.watchChildren(cardId, null),
        builder: (context, folders) => Live<Rows>(
          stream: () => folderRepo.watchFiles(cardId, null),
          builder: (context, loose) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SectionTitle(
              'Berkas',
              count: total == 0 ? null : total,
              action: 'Buka semua',
              onAction: () => _open(context),
            ),
            if (folders.isEmpty && loose.isEmpty)
              Text(
                readOnly
                    ? 'Belum ada berkas.'
                    : 'Buat folder, unggah file (maks. 20 MB), foto, atau tempel link Drive. Unggahan bisa disimpan offline.',
                style: context.tt.bodyMedium?.copyWith(color: hc.ink3),
              ),
            if (folders.isNotEmpty)
              TwoColumnGrid(children: [
                for (final f in folders.take(6)) _FolderTile(folder: f, onTap: () => _open(context, folderId: f['id'] as String)),
              ]),
            if (folders.length > 6)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('+${folders.length - 6} folder lain', style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
              ),
            if (loose.isNotEmpty) ...[
              const SizedBox(height: 10),
              FlatCard(
                padding: const EdgeInsets.all(6),
                child: Column(children: [
                  for (final f in loose.take(3)) FileRow(file: f, readOnly: readOnly),
                  if (loose.length > 3)
                    TextButton(onPressed: () => _open(context), child: Text('${loose.length - 3} berkas lain')),
                ]),
              ),
            ],
            if (!readOnly) ...[
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                PillButton(
                  label: 'Tambah',
                  icon: Icons.add_rounded,
                  kind: PillKind.soft,
                  onPressed: () => addFileFlow(context, cardId: cardId, teamId: teamId, folderId: null),
                ),
                PillButton(
                  label: 'Galeri foto',
                  icon: Icons.photo_library_rounded,
                  kind: PillKind.soft,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => GalleryScreen(cardId: cardId, teamId: teamId, canUpload: true)),
                  ),
                ),
              ]),
            ],
          ]),
        ),
      ),
    );
  }
}

class _FolderTile extends StatelessWidget {
  const _FolderTile({required this.folder, required this.onTap});

  final Map<String, dynamic> folder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final files = asInt(folder['file_count']);
    final sub = asInt(folder['folder_count']);
    return FlatCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      radius: 20,
      semanticLabel: 'Folder ${folder['name']}',
      child: Row(children: [
        IconTile(Icons.folder_rounded, tone: toneFor(folder['name'] as String?), size: 38),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(folder['name'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
            Text(
              [if (sub > 0) '$sub folder', '$files berkas'].join(' · '),
              style: context.tt.bodySmall?.copyWith(color: context.hc.ink3),
            ),
          ]),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Layar folder
// ---------------------------------------------------------------------------

class FolderScreen extends StatefulWidget {
  const FolderScreen({super.key, required this.cardId, required this.teamId, this.folderId, required this.readOnly});

  final String cardId;
  final String teamId;

  /// null = akar lomba.
  final String? folderId;
  final bool readOnly;

  @override
  State<FolderScreen> createState() => _FolderScreenState();
}

class _FolderScreenState extends State<FolderScreen> {
  String get cardId => widget.cardId;
  String get teamId => widget.teamId;
  String? get folderId => widget.folderId;
  bool get readOnly => widget.readOnly;

  final _selection = SelectionController<Map<String, dynamic>>();
  late final _actions = _fileActions();
  Rows _files = const [];

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  List<SelectAction<Map<String, dynamic>>> _fileActions() {
    String what(List<Map<String, dynamic>> items) => items.length == 1 ? '"${items.first['title']}"' : '${items.length} berkas';
    return [
      if (!readOnly)
        SelectAction(
          label: 'Pindahkan ke folder',
          icon: Icons.drive_file_move_rounded,
          tone: Tone.blue,
          run: (context, items) async {
            final target = await pickFolder(context, cardId: cardId, title: 'Pindahkan ${what(items)} ke');
            if (target == null || !context.mounted) return false;
            return runAction(context, () async {
              for (final f in items) {
                await folderRepo.moveFile(f['id'] as String, target.isEmpty ? null : target);
              }
            }, success: '${what(items)} dipindahkan');
          },
        ),
      SelectAction(
        label: 'Simpan offline',
        icon: Icons.download_for_offline_rounded,
        tone: Tone.lime,
        when: (items) => items.any((f) => f['kind'] == 'upload' && f['local_path'] == null),
        run: (context, items) async {
          for (final f in items.where((f) => f['kind'] == 'upload' && f['local_path'] == null)) {
            if (!context.mounted) break;
            await saveOffline(context, f);
          }
          return true;
        },
      ),
      if (!readOnly)
        SelectAction(
          label: 'Hapus',
          icon: Icons.delete_outline_rounded,
          danger: true,
          run: (context, items) async {
            final ok = await confirmDialog(
              context,
              title: 'Hapus ${what(items)}?',
              message: 'Berkas unggahan dihapus untuk semua anggota tim; link dihapus dari lomba.',
              confirm: 'Hapus',
            );
            if (!ok || !context.mounted) return false;
            return runAction(context, () async {
              for (final f in items) {
                await fileRepo.delete(f);
              }
            }, success: '${what(items)} dihapus');
          },
        ),
      SelectAction(
        label: 'Hapus salinan offline',
        icon: Icons.cloud_off_rounded,
        when: (items) => items.every((f) => f['local_path'] != null),
        run: (context, items) => runAction(context, () async {
          for (final f in items) {
            await offlineFiles.remove(f['id'] as String);
          }
        }, success: 'Salinan offline dihapus'),
      ),
      SelectAction(
        label: 'Buka',
        icon: Icons.open_in_new_rounded,
        single: true,
        run: (context, items) async {
          await openLombaFile(context, items.first);
          return true;
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SelectionScope<Map<String, dynamic>>(
        controller: _selection,
        actions: _actions,
        noun: 'berkas',
        all: () => {for (final f in _files) f['id'] as String: f},
        child: SafeArea(
        child: Live<Rows>(
          stream: () => folderRepo.watchChildren(cardId, folderId),
          builder: (context, folders) => Live<Rows>(
            stream: () => folderRepo.watchFiles(cardId, folderId),
            builder: (context, files) {
              _files = files;
              _selection.sync({for (final f in files) f['id'] as String: f});
              return ListView(
              padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40),
              children: [
                Row(children: [
                  CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
                  const Spacer(),
                  CircleIconButton(
                    icon: Icons.photo_library_rounded,
                    tooltip: 'Galeri foto',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(builder: (_) => GalleryScreen(cardId: cardId, teamId: teamId, canUpload: !readOnly)),
                    ),
                  ),
                  if (!readOnly) ...[
                    const SizedBox(width: 8),
                    CircleIconButton(
                      icon: Icons.add_rounded,
                      tooltip: 'Tambah',
                      background: Brand.lime,
                      foreground: Brand.ink,
                      onPressed: () => addFileFlow(context, cardId: cardId, teamId: teamId, folderId: folderId),
                    ),
                  ],
                ]),
                const SizedBox(height: 12),
                _Breadcrumb(cardId: cardId, teamId: teamId, folderId: folderId, readOnly: readOnly),
                const SizedBox(height: 14),
                if (folders.isEmpty && files.isEmpty)
                  EmptyState(
                    pose: Pose.baca,
                    who: Cast.koko,
                    compact: true,
                    title: 'Folder kosong',
                    message: readOnly ? 'Belum ada isi.' : 'Tekan + untuk membuat subfolder, mengunggah, atau menempel link.',
                  ),
                for (final f in folders)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FlatCard(
                      padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
                      radius: 20,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => FolderScreen(cardId: cardId, teamId: teamId, folderId: f['id'] as String, readOnly: readOnly),
                        ),
                      ),
                      onLongPress: readOnly ? null : () => _folderOptions(context, f),
                      child: Row(children: [
                        IconTile(Icons.folder_rounded, tone: toneFor(f['name'] as String?), size: 40),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(f['name'] as String? ?? '', style: context.tt.titleSmall),
                            Text(
                              [
                                if (asInt(f['folder_count']) > 0) '${asInt(f['folder_count'])} folder',
                                '${asInt(f['file_count'])} berkas',
                              ].join(' · '),
                              style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                            ),
                          ]),
                        ),
                        if (!readOnly)
                          CircleIconButton(
                            icon: Icons.more_horiz_rounded,
                            tooltip: 'Pilihan folder',
                            size: 40,
                            onPressed: () => _folderOptions(context, f),
                          ),
                      ]),
                    ),
                  ),
                if (files.isNotEmpty) ...[
                  if (folders.isNotEmpty) const SizedBox(height: 6),
                  FlatCard(
                    padding: const EdgeInsets.all(6),
                    child: Column(children: [
                      for (final f in files)
                        Selectable<Map<String, dynamic>>(
                          controller: _selection,
                          id: f['id'] as String,
                          item: f,
                          row: true,
                          radius: 18,
                          child: FileRow(file: f, readOnly: readOnly, selectable: true),
                        ),
                    ]),
                  ),
                ],
              ],
            );
            },
          ),
        ),
        ),
      ),
    );
  }

  Future<void> _folderOptions(BuildContext context, Map<String, dynamic> folder) async {
    final id = folder['id'] as String;
    final name = folder['name'] as String? ?? 'Folder';
    final choice = await showOptionsSheet<String>(
      context,
      title: name,
      options: const [
        SheetOption('rename', 'Ganti nama', Icons.edit_rounded),
        SheetOption('move', 'Pindahkan', Icons.drive_file_move_rounded),
        SheetOption('delete', 'Hapus folder', Icons.delete_outline_rounded,
            subtitle: 'Isinya pindah ke folder di atasnya', danger: true),
      ],
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case 'rename':
        final value = await askText(context, title: 'Ganti nama folder', initial: name, confirm: 'Simpan');
        if (value != null && value.trim().isNotEmpty && context.mounted) {
          await runAction(context, () => folderRepo.rename(id, value));
        }
      case 'move':
        final excluded = await folderRepo.descendants(id);
        if (!context.mounted) return;
        final target = await pickFolder(context, cardId: cardId, title: 'Pindahkan "$name" ke', excluded: excluded);
        if (target != null && context.mounted) {
          await runAction(context, () => folderRepo.moveFolder(id, target.isEmpty ? null : target), success: 'Folder dipindahkan');
        }
      case 'delete':
        final ok = await confirmDialog(
          context,
          title: 'Hapus folder "$name"?',
          message: 'Folder dihapus. Subfolder dan berkas di dalamnya pindah ke folder di atasnya, tidak ikut terhapus.',
          confirm: 'Hapus folder',
        );
        if (ok && context.mounted) await runAction(context, () => folderRepo.delete(id), success: 'Folder dihapus');
    }
  }
}

/// Jalur folder: Berkas › Deliverable › Draf. Ketuk bagian jalur untuk naik.
class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({required this.cardId, required this.teamId, required this.folderId, required this.readOnly});

  final String cardId;
  final String teamId;
  final String? folderId;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final id = folderId;
    if (id == null) return Text('Berkas', style: context.tt.displayLarge);
    return FutureBuilder<Rows>(
      future: folderRepo.path(id),
      builder: (context, snap) {
        final path = snap.data ?? const <Map<String, dynamic>>[];
        final name = path.isEmpty ? 'Folder' : path.last['name'] as String? ?? 'Folder';
        final parents = path.length > 1 ? path.sublist(0, path.length - 1) : const <Map<String, dynamic>>[];
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text('Berkas', style: context.tt.labelLarge?.copyWith(color: hc.ink3)),
            for (final p in parents) ...[
              Icon(Icons.chevron_right_rounded, size: 16, color: hc.ink3),
              Text(p['name'] as String? ?? '', style: context.tt.labelLarge?.copyWith(color: hc.ink3)),
            ],
          ]),
          const SizedBox(height: 4),
          Text(name, style: context.tt.displayLarge),
        ]);
      },
    );
  }

}

// ---------------------------------------------------------------------------
// Baris berkas
// ---------------------------------------------------------------------------

class FileRow extends StatelessWidget {
  const FileRow({super.key, required this.file, required this.readOnly, this.selectable = false});

  final Map<String, dynamic> file;
  final bool readOnly;

  /// Tahan lama dipakai untuk memilih (mode pilih), bukan membuka pilihan.
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final offline = file['local_path'] != null;
    final size = file['size_bytes'];
    final meta = [
      if (file['kind'] == 'link') Uri.tryParse(file['url'] as String? ?? '')?.host ?? 'link',
      if (size is num) formatBytes(size),
      if (offline) 'tersimpan offline',
    ].join(' · ');
    return Pressable(
      onTap: () => openLombaFile(context, file),
      onLongPress: selectable ? null : () => _fileOptions(context, file, readOnly),
      semanticLabel: 'Buka ${file['title']}',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(children: [
          IconTile(_fileIcon(file), tone: offline ? Tone.lime : Tone.lavender, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(file['title'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
              if (meta.isNotEmpty)
                Text(meta, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
            ]),
          ),
          CircleIconButton(
            icon: Icons.more_horiz_rounded,
            tooltip: 'Pilihan berkas',
            size: 40,
            onPressed: () => _fileOptions(context, file, readOnly),
          ),
        ]),
      ),
    );
  }
}

/// Membuka berkas: salinan offline jika ada, link sementara untuk unggahan,
/// atau link aslinya.
Future<void> openLombaFile(BuildContext context, Map<String, dynamic> file) async {
  final local = file['local_path'] as String?;
  try {
    if (local != null) {
      final result = await OpenFilex.open(local);
      if (result.type != ResultType.done && context.mounted) {
        showMessage(context, result.type == ResultType.noAppToOpen ? 'Tidak ada app untuk membuka berkas ini' : result.message);
      }
      return;
    }
    final String url;
    if (file['kind'] == 'link') {
      url = normalizeUrl(file['url'] as String? ?? '');
    } else {
      url = await fileRepo.signedUrl(file['storage_path'] as String);
    }
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) showMessage(context, 'Berkas tidak bisa dibuka');
  } catch (e) {
    if (context.mounted) showMessage(context, errorMessage(e));
  }
}

/// Menyimpan salinan offline, lalu mengingatkan jika total salinan sudah besar.
Future<void> saveOffline(BuildContext context, Map<String, dynamic> file) async {
  showMessage(context, 'Mengunduh…');
  final ok = await runAction(context, () => offlineFiles.save(file), success: 'Tersimpan offline');
  if (!ok || !context.mounted) return;
  final total = await offlineFiles.watchTotalBytes().first;
  if (total > offlineWarnBytes && context.mounted) {
    showMessage(context, 'Berkas offline sudah ${formatBytes(total)}. Hapus yang tidak perlu di Akun > Data dan sinkron.');
  }
}

Future<void> _fileOptions(BuildContext context, Map<String, dynamic> file, bool readOnly) async {
  final offline = file['local_path'] != null;
  final upload = file['kind'] == 'upload';
  final choice = await showOptionsSheet<String>(
    context,
    title: file['title'] as String? ?? 'Berkas',
    message: file['uploader_name'] == null
        ? null
        : 'Ditambahkan oleh ${file['uploader_name']} · ${formatDate(parseTime(file['created_at']))}',
    options: [
      const SheetOption('open', 'Buka', Icons.open_in_new_rounded, tone: Tone.blue),
      if (upload && !offline)
        const SheetOption('offline', 'Simpan offline', Icons.download_for_offline_rounded,
            subtitle: 'Bisa dibuka tanpa sinyal di HP ini', tone: Tone.lime),
      if (offline) const SheetOption('unoffline', 'Hapus salinan offline', Icons.cloud_off_rounded),
      if (!readOnly) const SheetOption('move', 'Pindahkan ke folder', Icons.drive_file_move_rounded),
      if (!readOnly) const SheetOption('delete', 'Hapus berkas', Icons.delete_outline_rounded, danger: true),
    ],
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case 'open':
      await openLombaFile(context, file);
    case 'offline':
      await saveOffline(context, file);
    case 'unoffline':
      await runAction(context, () => offlineFiles.remove(file['id'] as String), success: 'Salinan offline dihapus');
    case 'move':
      final target = await pickFolder(context, cardId: file['card_id'] as String, title: 'Pindahkan ke folder');
      if (target != null && context.mounted) {
        await runAction(context, () => folderRepo.moveFile(file['id'] as String, target.isEmpty ? null : target),
            success: 'Berkas dipindahkan');
      }
    case 'delete':
      final ok = await confirmDialog(
        context,
        title: 'Hapus berkas?',
        message: upload ? 'Berkas dihapus untuk semua anggota tim.' : 'Link ini dihapus dari lomba.',
        confirm: 'Hapus',
      );
      if (ok && context.mounted) await runAction(context, () => fileRepo.delete(file), success: 'Berkas dihapus');
  }
}

/// Pemilih folder tujuan. Mengembalikan id folder, '' untuk akar, atau null jika batal.
Future<String?> pickFolder(
  BuildContext context, {
  required String cardId,
  required String title,
  Set<String> excluded = const {},
}) async {
  final all = await folderRepo.watchAll(cardId).first;
  if (!context.mounted) return null;
  final byParent = <String?, List<Map<String, dynamic>>>{};
  for (final f in all) {
    byParent.putIfAbsent(f['parent_id'] as String?, () => []).add(f);
  }
  final known = all.map((f) => f['id'] as String).toSet();
  // Folder yang induknya belum tersinkron ditampilkan di akar.
  for (final f in all) {
    final parent = f['parent_id'] as String?;
    if (parent != null && !known.contains(parent)) byParent.putIfAbsent(null, () => []).add(f);
  }
  final ordered = <(Map<String, dynamic>, int)>[];
  void walk(String? parent, int depth) {
    for (final f in byParent[parent] ?? const <Map<String, dynamic>>[]) {
      if (excluded.contains(f['id'])) continue;
      ordered.add((f, depth));
      if (depth < 12) walk(f['id'] as String, depth + 1);
    }
  }

  walk(null, 0);
  return showOptionsSheet<String>(
    context,
    title: title,
    options: [
      const SheetOption('', 'Berkas (akar lomba)', Icons.home_rounded, tone: Tone.blue),
      for (final (f, depth) in ordered)
        SheetOption(
          f['id'] as String,
          '${'   ' * depth}${depth > 0 ? '└ ' : ''}${f['name']}',
          Icons.folder_rounded,
          tone: toneFor(f['name'] as String?),
        ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Menambah isi
// ---------------------------------------------------------------------------

/// Tombol +: subfolder, unggah file, foto, atau link.
Future<void> addFileFlow(BuildContext context, {required String cardId, required String teamId, String? folderId}) async {
  final how = await showOptionsSheet<String>(
    context,
    title: 'Tambah',
    options: const [
      SheetOption('folder', 'Folder baru', Icons.create_new_folder_rounded, tone: Tone.blue),
      SheetOption('photo', 'Foto', Icons.add_photo_alternate_rounded,
          subtitle: 'Dikecilkan otomatis supaya hemat kuota', tone: Tone.lime),
      SheetOption('upload', 'Unggah file', Icons.upload_file_rounded, subtitle: 'Maks. 20 MB, butuh internet', tone: Tone.lime),
      SheetOption('link', 'Tempel link', Icons.link_rounded,
          subtitle: 'Google Drive atau link lain, cocok untuk file besar', tone: Tone.lavender),
    ],
  );
  if (how == null || !context.mounted) return;
  switch (how) {
    case 'folder':
      final name = await askText(context, title: 'Folder baru', hint: 'Mis. Deliverable', confirm: 'Buat');
      if (name != null && name.trim().isNotEmpty && context.mounted) {
        await runAction(context, () => folderRepo.create(cardId: cardId, teamId: teamId, parentId: folderId, name: name));
      }
    case 'photo':
      await photoUploadFlow(context, cardId: cardId, teamId: teamId, folderId: folderId);
    case 'upload':
      await uploadFlow(context, cardId: cardId, teamId: teamId, folderId: folderId);
    case 'link':
      await linkFlow(context, cardId: cardId, teamId: teamId, folderId: folderId);
  }
}

Future<void> linkFlow(
  BuildContext context, {
  required String cardId,
  required String teamId,
  String? folderId,
  String? taskId,
  String? title,
}) async {
  final url = await askText(
    context,
    title: taskId == null ? 'Tempel link' : 'Lampirkan link',
    message: '${title == null ? '' : '"$title". '}Pastikan aksesnya dibuka untuk tim.',
    hint: 'drive.google.com/...',
    confirm: 'Lanjut',
    capitalization: TextCapitalization.none,
    keyboardType: TextInputType.url,
  );
  if (url == null || url.trim().isEmpty || !context.mounted) return;
  final name = title ?? await askText(context, title: 'Nama berkas', hint: 'Mis. Proposal final', confirm: 'Simpan');
  if (name == null || name.trim().isEmpty || !context.mounted) return;
  await runAction(
    context,
    () => fileRepo.attachLink(
      cardId: cardId,
      teamId: teamId,
      title: name,
      url: url,
      category: taskId == null ? 'lampiran' : 'administrasi',
      taskId: taskId,
      folderId: folderId,
    ),
    success: taskId == null ? 'Link tersimpan' : 'Terlampir. Persyaratan ditandai selesai.',
  );
}

/// Memilih lalu mengunggah satu file. Untuk persyaratan, [taskId] diisi dan
/// persyaratannya langsung selesai.
Future<void> uploadFlow(
  BuildContext context, {
  required String cardId,
  required String teamId,
  String? folderId,
  String? taskId,
  String? title,
}) async {
  final fs.XFile? picked;
  try {
    picked = await fs.openFile();
  } catch (e) {
    if (context.mounted) showMessage(context, errorMessage(e));
    return;
  }
  if (picked == null || !context.mounted) return;
  final file = picked;
  final size = await file.length();
  if (!context.mounted) return;
  if (size > maxUploadBytes) {
    showMessage(context, 'File ${formatBytes(size)}, lebih dari 20 MB. Simpan di Drive lalu tempel link-nya.');
    return;
  }
  showMessage(context, 'Mengunggah ${file.name}…');
  final bytes = await file.readAsBytes();
  if (!context.mounted) return;
  await runAction(
    context,
    () => fileRepo.upload(
      cardId: cardId,
      teamId: teamId,
      title: title ?? file.name,
      fileName: file.name,
      bytes: bytes,
      mimeType: file.mimeType,
      category: taskId == null ? 'lampiran' : 'administrasi',
      taskId: taskId,
      folderId: folderId,
    ),
    success: taskId == null ? 'Berkas terunggah' : 'Terunggah. Persyaratan ditandai selesai.',
  );
}

/// Memilih beberapa foto, mengecilkannya (sisi terpanjang 1600 px), lalu mengunggah.
Future<void> photoUploadFlow(BuildContext context, {required String cardId, required String teamId, String? folderId}) async {
  final List<fs.XFile> picked;
  try {
    picked = await fs.openFiles(acceptedTypeGroups: const [
      fs.XTypeGroup(label: 'Foto', extensions: ['jpg', 'jpeg', 'png', 'webp', 'heic'], mimeTypes: ['image/*']),
    ]);
  } catch (e) {
    if (context.mounted) showMessage(context, errorMessage(e));
    return;
  }
  if (picked.isEmpty || !context.mounted) return;
  var done = 0;
  var failed = 0;
  for (final photo in picked) {
    if (!context.mounted) return;
    showMessage(context, 'Mengunggah foto ${done + failed + 1} dari ${picked.length}…');
    try {
      final original = await photo.readAsBytes();
      final small = await compressPhoto(original);
      final Uint8List bytes = small ?? original;
      if (bytes.length > maxUploadBytes) throw StateError('Foto ${photo.name} lebih dari 20 MB');
      final base = photo.name.contains('.') ? photo.name.substring(0, photo.name.lastIndexOf('.')) : photo.name;
      await fileRepo.upload(
        cardId: cardId,
        teamId: teamId,
        title: base,
        fileName: small == null ? photo.name : '$base.jpg',
        bytes: bytes,
        mimeType: small == null ? (photo.mimeType ?? 'image/jpeg') : 'image/jpeg',
        category: 'dokumentasi',
        folderId: folderId,
      );
      done++;
    } catch (e) {
      failed++;
      if (context.mounted) showMessage(context, errorMessage(e));
    }
  }
  if (context.mounted && done > 0) {
    showMessage(context, failed == 0 ? '$done foto terunggah' : '$done foto terunggah, $failed gagal');
  }
}

/// Melampirkan berkas ke persyaratan: unggah file atau tempel link. Berkasnya
/// masuk folder "Administrasi" jika ada.
Future<void> attachFlow(
  BuildContext context, {
  required String cardId,
  required String teamId,
  required String taskId,
  required String title,
}) async {
  final how = await showOptionsSheet<String>(
    context,
    title: 'Lampirkan',
    message: title,
    options: const [
      SheetOption('upload', 'Unggah file', Icons.upload_file_rounded, subtitle: 'Maks. 20 MB, butuh internet', tone: Tone.lime),
      SheetOption('link', 'Tempel link', Icons.link_rounded, subtitle: 'Google Drive atau link lain', tone: Tone.blue),
    ],
  );
  if (how == null || !context.mounted) return;
  final folderId = await folderRepo.findRoot(cardId, 'Administrasi');
  if (!context.mounted) return;
  if (how == 'upload') {
    await uploadFlow(context, cardId: cardId, teamId: teamId, folderId: folderId, taskId: taskId, title: title);
  } else {
    await linkFlow(context, cardId: cardId, teamId: teamId, folderId: folderId, taskId: taskId, title: title);
  }
}
