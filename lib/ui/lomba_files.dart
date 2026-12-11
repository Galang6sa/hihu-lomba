import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/repositories.dart';
import '../domain/text_clean.dart';
import 'flows.dart';
import 'kit.dart';
import 'theme.dart';
import 'widgets.dart';

/// Berkas lomba: unggahan (maks. 20 MB, butuh internet) atau link. Unggahan
/// bisa disimpan offline per berkas; salinannya dibersihkan saat lomba
/// diarsipkan atau dihapus.

const fileCategoryLabels = <String, String>{
  'administrasi': 'Administrasi',
  'referensi': 'Referensi & daftar pustaka',
  'data_primer': 'Data primer',
  'data_sekunder': 'Data sekunder',
  'lampiran': 'Lampiran',
  'dokumentasi': 'Dokumentasi',
};

String formatBytes(num bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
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

/// Bagian "Berkas" di Ringkasan lomba.
class FilesSection extends StatelessWidget {
  const FilesSection({super.key, required this.cardId, required this.teamId, required this.readOnly});

  final String cardId;
  final String teamId;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<Rows>(
      stream: () => fileRepo.watchFiles(cardId),
      builder: (context, files) {
        final groups = <String, List<Map<String, dynamic>>>{};
        for (final f in files) {
          groups.putIfAbsent(f['category'] as String? ?? 'lampiran', () => []).add(f);
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle(
            'Berkas',
            count: files.isEmpty ? null : files.length,
            action: readOnly ? null : '+ Berkas',
            onAction: readOnly ? null : () => addFileFlow(context, cardId: cardId, teamId: teamId),
          ),
          if (files.isEmpty)
            Text(
              readOnly
                  ? 'Belum ada berkas.'
                  : 'Unggah file (maks. 20 MB) atau tempel link Drive. Unggahan bisa disimpan offline.',
              style: context.tt.bodyMedium?.copyWith(color: hc.ink3),
            )
          else
            FlatCard(
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (final entry in groups.entries) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 2),
                    child: Text(
                      fileCategoryLabels[entry.key] ?? entry.key,
                      style: context.tt.labelMedium?.copyWith(color: hc.ink3),
                    ),
                  ),
                  for (final f in entry.value) _FileRow(file: f, readOnly: readOnly),
                ],
              ]),
            ),
        ]);
      },
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({required this.file, required this.readOnly});

  final Map<String, dynamic> file;
  final bool readOnly;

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
      onLongPress: () => _fileOptions(context, file, readOnly),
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

Future<void> _fileOptions(BuildContext context, Map<String, dynamic> file, bool readOnly) async {
  final offline = file['local_path'] != null;
  final upload = file['kind'] == 'upload';
  final choice = await showOptionsSheet<String>(
    context,
    title: file['title'] as String? ?? 'Berkas',
    message: file['uploader_name'] == null ? null : 'Ditambahkan oleh ${file['uploader_name']}',
    options: [
      const SheetOption('open', 'Buka', Icons.open_in_new_rounded, tone: Tone.blue),
      if (upload && !offline)
        const SheetOption('offline', 'Simpan offline', Icons.download_for_offline_rounded,
            subtitle: 'Bisa dibuka tanpa sinyal di HP ini', tone: Tone.lime),
      if (offline) const SheetOption('unoffline', 'Hapus salinan offline', Icons.cloud_off_rounded),
      if (!readOnly) const SheetOption('delete', 'Hapus berkas', Icons.delete_outline_rounded, danger: true),
    ],
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case 'open':
      await openLombaFile(context, file);
    case 'offline':
      showMessage(context, 'Mengunduh…');
      await runAction(context, () => offlineFiles.save(file), success: 'Tersimpan offline');
    case 'unoffline':
      await runAction(context, () => offlineFiles.remove(file['id'] as String), success: 'Salinan offline dihapus');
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

/// Menambah berkas ke lomba: unggah file atau tempel link.
Future<void> addFileFlow(BuildContext context, {required String cardId, required String teamId}) async {
  final how = await showOptionsSheet<String>(
    context,
    title: 'Tambah berkas',
    options: const [
      SheetOption('upload', 'Unggah file', Icons.upload_file_rounded,
          subtitle: 'Maks. 20 MB, butuh internet', tone: Tone.lime),
      SheetOption('link', 'Tempel link', Icons.link_rounded,
          subtitle: 'Google Drive atau link lain, cocok untuk file besar', tone: Tone.blue),
    ],
  );
  if (how == null || !context.mounted) return;
  final category = await showOptionsSheet<String>(
    context,
    title: 'Masuk kategori apa?',
    options: [
      for (final e in fileCategoryLabels.entries) SheetOption(e.key, e.value, Icons.folder_rounded, tone: Tone.lavender),
    ],
  );
  if (category == null || !context.mounted) return;
  if (how == 'upload') {
    await uploadFlow(context, cardId: cardId, teamId: teamId, category: category);
    return;
  }
  final url = await askText(
    context,
    title: 'Tempel link',
    message: 'Pastikan aksesnya dibuka untuk tim.',
    hint: 'drive.google.com/...',
    confirm: 'Lanjut',
    capitalization: TextCapitalization.none,
    keyboardType: TextInputType.url,
  );
  if (url == null || !context.mounted) return;
  final title = await askText(context, title: 'Nama berkas', hint: 'Mis. Proposal final', confirm: 'Simpan');
  if (title == null || !context.mounted) return;
  await runAction(
    context,
    () => fileRepo.attachLink(cardId: cardId, teamId: teamId, title: title, url: url, category: category),
    success: 'Link tersimpan',
  );
}

/// Memilih lalu mengunggah satu file. Untuk persyaratan, [taskId] diisi dan
/// persyaratannya langsung selesai.
Future<void> uploadFlow(
  BuildContext context, {
  required String cardId,
  required String teamId,
  String category = 'lampiran',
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
      category: category,
      taskId: taskId,
    ),
    success: taskId == null ? 'Berkas terunggah' : 'Terunggah. Persyaratan ditandai selesai.',
  );
}

/// Melampirkan berkas ke persyaratan: unggah file atau tempel link.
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
  if (how == 'upload') {
    await uploadFlow(context, cardId: cardId, teamId: teamId, category: 'administrasi', taskId: taskId, title: title);
  } else {
    await attachLinkFlow(context, cardId: cardId, teamId: teamId, taskId: taskId, title: title);
  }
}
