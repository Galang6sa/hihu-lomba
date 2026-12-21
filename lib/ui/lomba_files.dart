import 'dart:typed_data';

import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/text_clean.dart';
import '../services/camera.dart';
import '../services/image_tools.dart';
import '../services/photo_picker.dart';
import '../services/upload_queue.dart';
import 'file_preview.dart';
import 'gallery.dart';
import 'kit.dart';
import 'mascot.dart';
import 'parts.dart';
import 'selection.dart';
import 'theme.dart';
import 'widgets.dart';

/// Berkas lomba dalam folder bertingkat seperti Drive: tampilan daftar atau
/// kotak, thumbnail gambar, dan pratinjau gambar/PDF di dalam app. Unggahan
/// masuk antrean: tetap jalan walau layar ditutup dan menunggu saat offline.
/// Unggahan bisa disimpan offline per berkas; salinannya dibersihkan saat
/// lomba diarsipkan atau dihapus.

/// Batas yang memicu peringatan berkas offline di HP.
const offlineWarnBytes = 500 * 1024 * 1024;

const _settingView = 'tampilan_berkas';

String formatBytes(num bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
}

IconData fileIcon(Map<String, dynamic> f) {
  if (f['kind'] == 'link') return Icons.link_rounded;
  final mime = f['mime_type'] as String? ?? '';
  if (mime.startsWith('image/')) return Icons.image_rounded;
  if (mime.contains('pdf')) return Icons.picture_as_pdf_rounded;
  if (mime.contains('sheet') || mime.contains('excel')) return Icons.table_chart_rounded;
  if (mime.contains('presentation') || mime.contains('powerpoint')) return Icons.slideshow_rounded;
  return Icons.description_rounded;
}


// ---------------------------------------------------------------------------
// Penjelajah berkas (tab Berkas dan layar folder)
// ---------------------------------------------------------------------------

/// Layar satu folder (dibuka dari tab Berkas).
class FolderScreen extends StatelessWidget {
  const FolderScreen({super.key, required this.cardId, required this.teamId, this.folderId, required this.readOnly});

  final String cardId;
  final String teamId;

  /// null = akar lomba.
  final String? folderId;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FilesBrowser(cardId: cardId, teamId: teamId, folderId: folderId, readOnly: readOnly),
      ),
    );
  }
}

/// Isi satu folder: folder dan berkas dalam tampilan daftar atau kotak,
/// ditambah berkas yang masih di antrean unggah. Tahan lama (atau tombol
/// Pilih) untuk memilih folder maupun berkas, lalu jalankan aksi sekaligus.
class FilesBrowser extends StatefulWidget {
  const FilesBrowser({
    super.key,
    required this.cardId,
    required this.teamId,
    this.folderId,
    required this.readOnly,
    this.embedded = false,
  });

  final String cardId;
  final String teamId;
  final String? folderId;
  final bool readOnly;

  /// Di dalam tab halaman lomba: tanpa tombol kembali dan judul besar.
  final bool embedded;

  @override
  State<FilesBrowser> createState() => _FilesBrowserState();
}

class _FilesBrowserState extends State<FilesBrowser> {
  String get cardId => widget.cardId;
  String get teamId => widget.teamId;
  String? get folderId => widget.folderId;
  bool get readOnly => widget.readOnly;

  final _selection = SelectionController<Map<String, dynamic>>();
  late final _actions = _bulkActions();
  Map<String, Map<String, dynamic>> _all = const {};

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  static bool _isFolder(Map<String, dynamic> item) => item['_type'] == 'folder';

  List<BulkAction<Map<String, dynamic>>> _bulkActions() {
    String what(List<Map<String, dynamic>> items) {
      if (items.length == 1) return '"${items.first['title'] ?? items.first['name']}"';
      final folders = items.where(_isFolder).length;
      final files = items.length - folders;
      return [if (folders > 0) '$folders folder', if (files > 0) '$files berkas'].join(' dan ');
    }

    return [
      BulkAction(
        label: 'Buka',
        icon: Icons.open_in_new_rounded,
        single: true,
        run: (context, items) async {
          final item = items.first;
          if (_isFolder(item)) {
            await _openFolder(context, item['id'] as String);
          } else {
            await openLombaFile(context, item);
          }
          return true;
        },
      ),
      if (!readOnly)
        BulkAction(
          label: 'Pindahkan',
          icon: Icons.drive_file_move_rounded,
          tone: Tone.blue,
          run: (context, items) async {
            final excluded = <String>{};
            for (final f in items.where(_isFolder)) {
              excluded
                ..add(f['id'] as String)
                ..addAll(await folderRepo.descendants(f['id'] as String));
            }
            if (!context.mounted) return false;
            final target = await pickFolder(context, cardId: cardId, title: 'Pindahkan ${what(items)} ke', excluded: excluded);
            if (target == null || !context.mounted) return false;
            return runAction(context, () async {
              for (final f in items) {
                if (_isFolder(f)) {
                  await folderRepo.moveFolder(f['id'] as String, target.isEmpty ? null : target);
                } else {
                  await folderRepo.moveFile(f['id'] as String, target.isEmpty ? null : target);
                }
              }
            }, success: '${what(items)} dipindahkan');
          },
        ),
      if (!readOnly)
        BulkAction(
          label: 'Ganti nama',
          icon: Icons.edit_rounded,
          single: true,
          run: (context, items) async {
            final item = items.first;
            final folder = _isFolder(item);
            final current = (folder ? item['name'] : item['title']) as String? ?? '';
            final value = await askText(context, title: folder ? 'Ganti nama folder' : 'Ganti nama berkas', initial: current);
            if (value == null || value.trim().isEmpty || !context.mounted) return false;
            return runAction(
              context,
              () => folder ? folderRepo.rename(item['id'] as String, value) : fileRepo.rename(item['id'] as String, value),
            );
          },
        ),
      BulkAction(
        label: 'Simpan offline',
        icon: Icons.download_for_offline_rounded,
        tone: Tone.lime,
        when: (items) => items.any((f) => !_isFolder(f) && f['kind'] == 'upload' && f['local_path'] == null),
        run: (context, items) async {
          for (final f in items.where((f) => !_isFolder(f) && f['kind'] == 'upload' && f['local_path'] == null)) {
            if (!context.mounted) break;
            await saveOffline(context, f);
          }
          return true;
        },
      ),
      BulkAction(
        label: 'Hapus salinan offline',
        icon: Icons.cloud_off_rounded,
        when: (items) => items.every((f) => !_isFolder(f) && f['local_path'] != null),
        run: (context, items) => runAction(context, () async {
          for (final f in items) {
            await offlineFiles.remove(f['id'] as String);
          }
        }, success: 'Salinan offline dihapus'),
      ),
      if (!readOnly)
        BulkAction(
          label: 'Hapus',
          icon: Icons.delete_outline_rounded,
          danger: true,
          run: (context, items) async {
            final hasFolder = items.any(_isFolder);
            final ok = await confirmDialog(
              context,
              title: 'Hapus ${what(items)}?',
              message: [
                if (items.any((f) => !_isFolder(f))) 'Berkas unggahan dihapus untuk semua anggota tim; link dihapus dari lomba.',
                if (hasFolder) 'Isi folder yang dihapus pindah ke folder di atasnya, tidak ikut terhapus.',
              ].join(' '),
              confirm: 'Hapus',
            );
            if (!ok || !context.mounted) return false;
            return runAction(context, () async {
              for (final f in items) {
                if (_isFolder(f)) {
                  await folderRepo.delete(f['id'] as String);
                } else {
                  await fileRepo.delete(f);
                }
              }
            }, success: '${what(items)} dihapus');
          },
        ),
    ];
  }

  Future<void> _openFolder(BuildContext context, String id) => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => FolderScreen(cardId: cardId, teamId: teamId, folderId: id, readOnly: readOnly)),
      );

  @override
  Widget build(BuildContext context) {
    return SelectionScope<Map<String, dynamic>>(
      controller: _selection,
      actions: _actions,
      noun: 'item',
      all: () => _all,
      child: Live<String?>(
        stream: () => accountRepo.watchSetting(_settingView),
        builder: (context, view) => Live<Rows>(
          stream: () => folderRepo.watchChildren(cardId, folderId),
          builder: (context, folderRows) => Live<Rows>(
            stream: () => folderRepo.watchFiles(cardId, folderId),
            builder: (context, files) {
              final folders = [for (final f in folderRows) {...f, '_type': 'folder', 'title': f['name']}];
              _all = {
                for (final f in folders) 'folder:${f['id']}': f,
                for (final f in files) 'file:${f['id']}': f,
              };
              _selection.sync(_all);
              final grid = view == 'kotak';
              return ValueListenableBuilder<List<UploadJob>>(
                valueListenable: uploadQueue.jobs,
                builder: (context, jobs, _) {
                  final pending = jobs.where((j) => j.cardId == cardId && j.folderId == folderId).toList();
                  return ListView(
                    padding: EdgeInsets.fromLTRB(hPage, widget.embedded ? 12 : 4, hPage, widget.embedded ? 120 : 40),
                    children: [
                      _header(context, grid),
                      const SizedBox(height: 14),
                      if (folders.isEmpty && files.isEmpty && pending.isEmpty)
                        EmptyState(
                          pose: Pose.baca,
                          who: Cast.koko,
                          compact: true,
                          title: folderId == null ? 'Belum ada berkas' : 'Folder kosong',
                          message: readOnly
                              ? 'Belum ada isi.'
                              : 'Tekan + untuk membuat folder, memotret, mengunggah, atau menempel link Drive.',
                        ),
                      for (final job in pending) _PendingRow(job: job),
                      if (grid)
                        _grid(context, folders, files)
                      else ...[
                        for (final f in folders)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: BulkItem<Map<String, dynamic>>(
                              controller: _selection,
                              id: 'folder:${f['id']}',
                              item: f,
                              radius: 20,
                              child: _FolderRow(folder: f, onTap: () => _openFolder(context, f['id'] as String)),
                            ),
                          ),
                        if (files.isNotEmpty)
                          FlatCard(
                            padding: const EdgeInsets.all(6),
                            child: Column(children: [
                              for (final f in files)
                                BulkItem<Map<String, dynamic>>(
                                  controller: _selection,
                                  id: 'file:${f['id']}',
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
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, bool grid) {
    final hc = context.hc;
    final buttons = <Widget>[
      CircleIconButton(
        icon: grid ? Icons.view_list_rounded : Icons.grid_view_rounded,
        tooltip: grid ? 'Tampilan daftar' : 'Tampilan kotak',
        onPressed: () => accountRepo.setSetting(_settingView, grid ? 'daftar' : 'kotak'),
      ),
      const SizedBox(width: 8),
      PickButton<Map<String, dynamic>>(controller: _selection),
      const SizedBox(width: 8),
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
    ];
    if (widget.embedded && folderId == null) {
      return Row(children: [
        Expanded(
          child: Text('Tahan lama untuk memilih', style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
        ),
        ...buttons,
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        if (!widget.embedded)
          CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
        const Spacer(),
        ...buttons,
      ]),
      const SizedBox(height: 12),
      _Breadcrumb(cardId: cardId, teamId: teamId, folderId: folderId, readOnly: readOnly),
    ]);
  }

  Widget _grid(BuildContext context, List<Map<String, dynamic>> folders, Rows files) {
    return LayoutBuilder(builder: (context, box) {
      final columns = box.maxWidth >= 720 ? 5 : (box.maxWidth >= 520 ? 4 : (box.maxWidth >= 340 ? 3 : 2));
      final items = [...folders, ...files];
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.78,
        ),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final item = items[i];
          final folder = _isFolder(item);
          return BulkItem<Map<String, dynamic>>(
            controller: _selection,
            id: folder ? 'folder:${item['id']}' : 'file:${item['id']}',
            item: item,
            radius: 20,
            child: folder
                ? _FolderTile(folder: item, onTap: () => _openFolder(context, item['id'] as String))
                : FileTile(file: item),
          );
        },
      );
    });
  }
}

class _FolderRow extends StatelessWidget {
  const _FolderRow({required this.folder, required this.onTap});

  final Map<String, dynamic> folder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return FlatCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      radius: 20,
      onTap: onTap,
      semanticLabel: 'Folder ${folder['name']}',
      child: Row(children: [
        IconTile(Icons.folder_rounded, tone: toneFor(folder['name'] as String?), size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(folder['name'] as String? ?? '', style: context.tt.titleSmall),
            Text(_folderMeta(folder), style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
          ]),
        ),
        Icon(Icons.chevron_right_rounded, color: hc.ink3),
      ]),
    );
  }
}

String _folderMeta(Map<String, dynamic> f) => [
      if (asInt(f['folder_count']) > 0) '${asInt(f['folder_count'])} folder',
      '${asInt(f['file_count'])} berkas',
    ].join(' · ');

class _FolderTile extends StatelessWidget {
  const _FolderTile({required this.folder, required this.onTap});

  final Map<String, dynamic> folder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final tone = toneFor(folder['name'] as String?);
    return FlatCard(
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      radius: 20,
      semanticLabel: 'Folder ${folder['name']}',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(color: hc.tone(tone).soft, borderRadius: BorderRadius.circular(14)),
            child: Center(child: Icon(Icons.folder_rounded, size: 40, color: hc.tone(tone).strong)),
          ),
        ),
        const SizedBox(height: 8),
        Text(folder['name'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
        Text(_folderMeta(folder), maxLines: 1, overflow: TextOverflow.ellipsis,
            style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
      ]),
    );
  }
}

/// Berkas di antrean unggah: menunggu internet, sedang diunggah, atau gagal.
class _PendingRow extends StatelessWidget {
  const _PendingRow({required this.job});

  final UploadJob job;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final failed = job.error != null;
    final status = failed
        ? 'Gagal: ${job.error}'
        : (job.running ? 'Mengunggah… ${formatBytes(job.size)}' : 'Menunggu internet · terunggah otomatis');
    final thumb = job.thumb;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FlatCard(
        padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
        radius: 20,
        color: failed ? hc.tone(Tone.coral).soft : null,
        child: Row(children: [
          SizedBox(
            width: 40,
            height: 40,
            child: thumb != null
                ? ClipRRect(borderRadius: BorderRadius.circular(12), child: base64Image(thumb, fit: BoxFit.cover))
                : IconTile(Icons.upload_file_rounded, tone: failed ? Tone.coral : Tone.blue, size: 40),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(job.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
              Text(status, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: context.tt.bodySmall?.copyWith(color: failed ? hc.tone(Tone.coral).ink : hc.ink3)),
            ]),
          ),
          if (job.running)
            const Padding(
              padding: EdgeInsets.all(10),
              child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.4)),
            )
          else ...[
            if (failed)
              IconButton(tooltip: 'Coba lagi', icon: const Icon(Icons.refresh_rounded), onPressed: () => uploadQueue.retry(job.id)),
            IconButton(tooltip: 'Batalkan unggahan', icon: const Icon(Icons.close_rounded), onPressed: () => uploadQueue.cancel(job.id)),
          ],
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Baris dan kotak berkas
// ---------------------------------------------------------------------------

String _fileMeta(Map<String, dynamic> file) {
  final size = file['size_bytes'];
  return [
    if (file['kind'] == 'link') Uri.tryParse(file['url'] as String? ?? '')?.host ?? 'link',
    if (size is num) formatBytes(size),
    if (file['local_path'] != null) 'offline',
  ].join(' · ');
}

class FileRow extends StatelessWidget {
  const FileRow({super.key, required this.file, required this.readOnly, this.selectable = false});

  final Map<String, dynamic> file;
  final bool readOnly;

  /// Di dalam daftar yang bisa dipilih: tahan lama untuk memilih (diatur
  /// BulkItem), menu satu berkas lewat tombol ⋯.
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final offline = file['local_path'] != null;
    final meta = _fileMeta(file);
    final thumb = file['thumb_data'] as String?;
    return Pressable(
      onTap: () => openLombaFile(context, file),
      semanticLabel: 'Buka ${file['title']}',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(children: [
          SizedBox(
            width: 40,
            height: 40,
            child: thumb != null
                ? ClipRRect(borderRadius: BorderRadius.circular(12), child: base64Image(thumb, fit: BoxFit.cover))
                : IconTile(fileIcon(file), tone: offline ? Tone.lime : Tone.lavender, size: 40),
          ),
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

/// Berkas dalam tampilan kotak: thumbnail untuk gambar, ikon untuk lainnya.
class FileTile extends StatelessWidget {
  const FileTile({super.key, required this.file});

  final Map<String, dynamic> file;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final thumb = file['thumb_data'] as String?;
    final offline = file['local_path'] != null;
    final tone = offline ? Tone.lime : Tone.lavender;
    return FlatCard(
      onTap: () => openLombaFile(context, file),
      padding: const EdgeInsets.all(8),
      radius: 20,
      semanticLabel: 'Buka ${file['title']}',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: thumb != null
                ? SizedBox.expand(child: base64Image(thumb, fit: BoxFit.cover))
                : Container(
                    color: hc.tone(tone).soft,
                    child: Center(child: Icon(fileIcon(file), size: 34, color: hc.tone(tone).strong)),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(file['title'] as String? ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.labelLarge),
      ]),
    );
  }
}

/// Membuka berkas. Gambar dan PDF tampil di dalam app; link dibuka di app
/// yang sesuai (mis. Google Drive); berkas lain diunduh lalu dibuka dengan
/// app yang terpasang, bukan lewat browser.
Future<void> openLombaFile(BuildContext context, Map<String, dynamic> file) async {
  try {
    if (file['kind'] == 'link') {
      final ok = await launchUrl(Uri.parse(normalizeUrl(file['url'] as String? ?? '')), mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) showMessage(context, 'Link tidak bisa dibuka');
      return;
    }
    if (canPreview(file)) {
      await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => FilePreviewScreen(file: file)));
      return;
    }
    if (file['local_path'] == null) showMessage(context, 'Mengunduh ${file['title'] ?? 'berkas'}…');
    final path = await fileLocalCopy(file);
    final result = await OpenFilex.open(path);
    if (result.type != ResultType.done && context.mounted) {
      showMessage(context, result.type == ResultType.noAppToOpen ? 'Tidak ada app untuk membuka berkas ini' : result.message);
    }
  } catch (e) {
    if (context.mounted) showMessage(context, errorMessage(e));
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
      SheetOption('open', canPreview(file) ? 'Lihat' : 'Buka', Icons.visibility_rounded, tone: Tone.blue),
      if (upload && !offline)
        const SheetOption('offline', 'Simpan offline', Icons.download_for_offline_rounded,
            subtitle: 'Bisa dibuka tanpa sinyal di HP ini', tone: Tone.lime),
      if (offline) const SheetOption('unoffline', 'Hapus salinan offline', Icons.cloud_off_rounded),
      if (!readOnly) const SheetOption('rename', 'Ganti nama', Icons.edit_rounded),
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
    case 'rename':
      final value = await askText(context, title: 'Ganti nama berkas', initial: file['title'] as String?);
      if (value != null && value.trim().isNotEmpty && context.mounted) {
        await runAction(context, () => fileRepo.rename(file['id'] as String, value));
      }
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

// ---------------------------------------------------------------------------
// Menambah isi
// ---------------------------------------------------------------------------

/// Tombol + di folder: subfolder, kamera, foto, unggah file, atau link.
Future<void> addFileFlow(BuildContext context, {required String cardId, required String teamId, String? folderId}) =>
    uploadChoiceFlow(context, cardId: cardId, teamId: teamId, folderId: folderId, withFolder: true);

/// Pilihan cara menambah berkas (juga dipakai panel tombol +).
Future<void> uploadChoiceFlow(
  BuildContext context, {
  required String cardId,
  required String teamId,
  String? folderId,
  bool withFolder = false,
}) async {
  final how = await showOptionsSheet<String>(
    context,
    title: 'Tambah berkas',
    options: [
      if (withFolder) const SheetOption('folder', 'Folder baru', Icons.create_new_folder_rounded, tone: Tone.blue),
      const SheetOption('camera', 'Kamera', Icons.photo_camera_rounded,
          subtitle: 'Potret dokumen atau momen, langsung dikecilkan', tone: Tone.coral),
      const SheetOption('photo', 'Galeri', Icons.add_photo_alternate_rounded,
          subtitle: 'Pilih beberapa foto sekaligus, dikecilkan otomatis', tone: Tone.lime),
      const SheetOption('photo_app', 'Google Photos atau app lain', Icons.photo_library_rounded,
          subtitle: 'Untuk foto yang hanya ada di cloud', tone: Tone.lime),
      const SheetOption('upload', 'Unggah file', Icons.upload_file_rounded,
          subtitle: 'PDF, Word, dan lainnya. Maks. 20 MB', tone: Tone.lime),
      const SheetOption('link', 'Tempel link', Icons.link_rounded,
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
    case 'camera':
      await cameraUploadFlow(context, cardId: cardId, teamId: teamId, folderId: folderId);
    case 'photo':
      await photoUploadFlow(context, cardId: cardId, teamId: teamId, folderId: folderId, source: PhotoSource.galeri);
    case 'photo_app':
      await photoUploadFlow(context, cardId: cardId, teamId: teamId, folderId: folderId, source: PhotoSource.appLain);
    case 'upload':
      await uploadFlow(context, cardId: cardId, teamId: teamId, folderId: folderId);
    case 'link':
      await linkFlow(context, cardId: cardId, teamId: teamId, folderId: folderId);
  }
}

/// Pesan setelah berkas masuk antrean: online = sedang diunggah, offline =
/// terunggah otomatis nanti. Hasil akhirnya diumumkan lewat pesan global.
void _queuedMessage(BuildContext context, String what) {
  final online = db.currentStatus.connected;
  showMessage(
    context,
    online ? 'Mengunggah $what. Boleh tinggalkan layar ini.' : 'Belum ada internet. $what terunggah otomatis saat online.',
  );
}

/// Memilih lalu mengunggah satu file lewat antrean. Untuk persyaratan,
/// [taskId] diisi dan persyaratannya selesai begitu unggahan berhasil.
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
  final ok = await runAction(
    context,
    () async => uploadQueue.enqueue(
      cardId: cardId,
      teamId: teamId,
      title: title ?? file.name,
      fileName: file.name,
      bytes: await file.readAsBytes(),
      mimeType: file.mimeType,
      category: taskId == null ? 'lampiran' : 'administrasi',
      taskId: taskId,
      folderId: folderId,
    ),
  );
  if (ok && context.mounted) _queuedMessage(context, file.name);
}

Future<void> _enqueuePhoto(
  Uint8List original,
  String name, {
  required String cardId,
  required String teamId,
  String? folderId,
  String? taskId,
  String? title,
  String category = 'dokumentasi',
}) async {
  final small = await compressPhoto(original);
  final bytes = small ?? original;
  final base = name.contains('.') ? name.substring(0, name.lastIndexOf('.')) : name;
  await uploadQueue.enqueue(
    cardId: cardId,
    teamId: teamId,
    title: title ?? base,
    fileName: small == null ? name : '$base.jpg',
    bytes: bytes,
    mimeType: 'image/jpeg',
    category: category,
    taskId: taskId,
    folderId: folderId,
  );
}

/// Memilih beberapa foto, mengecilkannya (sisi terpanjang 1600 px), lalu
/// memasukkannya ke antrean unggah. Tanpa [source], pengguna memilih dulu:
/// galeri HP atau Google Photos/app lain.
Future<void> photoUploadFlow(
  BuildContext context, {
  required String cardId,
  required String teamId,
  String? folderId,
  PhotoSource? source,
}) async {
  final from = source ??
      await showOptionsSheet<PhotoSource>(
        context,
        title: 'Ambil foto dari',
        options: const [
          SheetOption(PhotoSource.galeri, 'Galeri', Icons.add_photo_alternate_rounded,
              subtitle: 'Pilih beberapa foto sekaligus', tone: Tone.lime),
          SheetOption(PhotoSource.appLain, 'Google Photos atau app lain', Icons.photo_library_rounded,
              subtitle: 'Untuk foto yang hanya ada di cloud', tone: Tone.lime),
        ],
      );
  if (from == null || !context.mounted) return;
  final List<PickedPhoto> picked;
  try {
    picked = await pickPhotos(source: from);
  } catch (e) {
    if (context.mounted) showMessage(context, errorMessage(e));
    return;
  }
  if (picked.isEmpty) return;
  if (context.mounted) showMessage(context, 'Menyiapkan ${picked.length} foto…');
  var failed = 0;
  for (final photo in picked) {
    try {
      await _enqueuePhoto(photo.bytes, photo.name, cardId: cardId, teamId: teamId, folderId: folderId);
    } catch (_) {
      failed++;
    }
  }
  if (context.mounted) {
    _queuedMessage(context, failed == 0 ? '${picked.length} foto' : '${picked.length - failed} foto ($failed tidak terbaca)');
  }
}

/// Memotret langsung dari kamera. Untuk persyaratan (mis. foto KTM),
/// [taskId] diisi dan persyaratannya selesai begitu unggahan berhasil.
Future<void> cameraUploadFlow(
  BuildContext context, {
  required String cardId,
  required String teamId,
  String? folderId,
  String? taskId,
  String? title,
}) async {
  final Uint8List? bytes;
  try {
    bytes = await takePhoto();
  } catch (e) {
    if (context.mounted) showMessage(context, errorMessage(e));
    return;
  }
  if (bytes == null || !context.mounted) return;
  final stamp = DateTime.now();
  final name = 'Foto ${formatDate(stamp)} ${stamp.hour.toString().padLeft(2, '0')}.${stamp.minute.toString().padLeft(2, '0')}';
  final ok = await runAction(
    context,
    () => _enqueuePhoto(
      bytes!,
      '$name.jpg',
      cardId: cardId,
      teamId: teamId,
      folderId: folderId,
      taskId: taskId,
      title: title ?? name,
      category: taskId == null ? 'dokumentasi' : 'administrasi',
    ),
  );
  if (ok && context.mounted) _queuedMessage(context, 'foto');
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

/// Melampirkan berkas ke persyaratan: foto dari kamera, unggah file, atau
/// tempel link. Berkasnya masuk folder "Administrasi" jika ada.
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
      SheetOption('camera', 'Foto dengan kamera', Icons.photo_camera_rounded,
          subtitle: 'Cocok untuk KTM, surat, atau bukti bayar', tone: Tone.coral),
      SheetOption('upload', 'Unggah file', Icons.upload_file_rounded, subtitle: 'Maks. 20 MB', tone: Tone.lime),
      SheetOption('link', 'Tempel link', Icons.link_rounded, subtitle: 'Google Drive atau link lain', tone: Tone.blue),
    ],
  );
  if (how == null || !context.mounted) return;
  final folderId = await folderRepo.findRoot(cardId, 'Administrasi');
  if (!context.mounted) return;
  switch (how) {
    case 'camera':
      await cameraUploadFlow(context, cardId: cardId, teamId: teamId, folderId: folderId, taskId: taskId, title: title);
    case 'upload':
      await uploadFlow(context, cardId: cardId, teamId: teamId, folderId: folderId, taskId: taskId, title: title);
    default:
      await linkFlow(context, cardId: cardId, teamId: teamId, folderId: folderId, taskId: taskId, title: title);
  }
}
