import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/repositories.dart';
import '../services/pdf_render.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';
import 'widgets.dart';

/// Pratinjau berkas di dalam app, supaya mengecek isi tidak perlu pindah ke
/// browser: gambar bisa di-zoom, PDF ditampilkan per halaman. Berkas lain
/// (Word, Excel, PPT) diunduh lalu dibuka dengan app yang terpasang.

bool isImageFile(Map<String, dynamic> f) {
  final mime = f['mime_type'] as String? ?? '';
  final name = '${f['storage_path'] ?? f['title'] ?? ''}'.toLowerCase();
  return mime.startsWith('image/') || RegExp(r'\.(jpe?g|png|webp|gif)$').hasMatch(name);
}

bool isPdfFile(Map<String, dynamic> f) {
  final mime = f['mime_type'] as String? ?? '';
  final name = '${f['storage_path'] ?? f['title'] ?? ''}'.toLowerCase();
  return mime.contains('pdf') || name.endsWith('.pdf');
}

bool canPreview(Map<String, dynamic> f) => f['kind'] == 'upload' && (isImageFile(f) || isPdfFile(f));

/// Salinan berkas di HP: salinan offline kalau ada, kalau tidak diunduh ke
/// cache (dipakai ulang selama cache belum dibersihkan sistem).
Future<String> fileLocalCopy(Map<String, dynamic> file) async {
  final offline = file['local_path'] as String?;
  if (offline != null && File(offline).existsSync()) return offline;
  final storagePath = file['storage_path'] as String?;
  if (storagePath == null) throw StateError('Berkas ini tidak punya isi di server');
  final dir = Directory(p.join((await getTemporaryDirectory()).path, 'pratinjau'));
  if (!dir.existsSync()) dir.createSync(recursive: true);
  final target = File(p.join(dir.path, p.basename(storagePath)));
  if (target.existsSync() && target.lengthSync() > 0) return target.path;
  final Uint8List bytes = await fileRepo.download(storagePath);
  await target.writeAsBytes(bytes, flush: true);
  return target.path;
}

class FilePreviewScreen extends StatefulWidget {
  const FilePreviewScreen({super.key, required this.file});

  final Map<String, dynamic> file;

  @override
  State<FilePreviewScreen> createState() => _FilePreviewScreenState();
}

class _FilePreviewScreenState extends State<FilePreviewScreen> {
  late Future<String> _path = fileLocalCopy(widget.file);
  Future<int>? _pages;
  final _rendered = <int, Future<Uint8List?>>{};

  void _reload() => setState(() {
        _path = fileLocalCopy(widget.file);
        _pages = null;
        _rendered.clear();
      });

  Future<void> _share(String path) async {
    await SharePlus.instance.share(ShareParams(files: [fs.XFile(path)], text: widget.file['title'] as String?));
  }

  Future<void> _openOutside(String path) async {
    final result = await OpenFilex.open(path);
    if (result.type != ResultType.done && mounted) {
      showMessage(context, result.type == ResultType.noAppToOpen ? 'Tidak ada app untuk membuka berkas ini' : result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final title = widget.file['title'] as String? ?? 'Berkas';
    return Scaffold(
      backgroundColor: hc.anchor,
      body: SafeArea(
        child: FutureBuilder<String>(
          future: _path,
          builder: (context, snap) {
            final path = snap.data;
            return Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                child: Row(children: [
                  IconButton(
                    tooltip: 'Kembali',
                    icon: Icon(Icons.arrow_back_rounded, color: hc.onAnchor),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                  Expanded(
                    child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: context.tt.titleMedium?.copyWith(color: hc.onAnchor)),
                  ),
                  if (path != null) ...[
                    IconButton(
                      tooltip: 'Bagikan',
                      icon: Icon(Icons.share_rounded, color: hc.onAnchor),
                      onPressed: () => _share(path),
                    ),
                    IconButton(
                      tooltip: 'Buka di app lain',
                      icon: Icon(Icons.open_in_new_rounded, color: hc.onAnchor),
                      onPressed: () => _openOutside(path),
                    ),
                  ],
                ]),
              ),
              Expanded(child: _body(context, snap)),
            ]);
          },
        ),
      ),
    );
  }

  Widget _body(BuildContext context, AsyncSnapshot<String> snap) {
    final hc = context.hc;
    if (snap.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: EmptyState(
            pose: Pose.panik,
            who: Cast.koko,
            title: 'Berkas belum bisa ditampilkan',
            message: errorMessage(snap.error!),
            action: PillButton(label: 'Coba lagi', icon: Icons.refresh_rounded, onPressed: _reload),
          ),
        ),
      );
    }
    final path = snap.data;
    if (path == null) {
      return Center(child: CircularProgressIndicator(color: hc.onAnchor));
    }
    if (isImageFile(widget.file)) {
      return InteractiveViewer(
        maxScale: 6,
        child: Center(
          child: Image.file(
            File(path),
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Text('Gambar tidak bisa dibaca', style: TextStyle(color: hc.onAnchor)),
          ),
        ),
      );
    }
    _pages ??= pdfPageCount(path);
    return FutureBuilder<int>(
      future: _pages,
      builder: (context, pages) {
        if (pages.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(errorMessage(pages.error!), textAlign: TextAlign.center, style: TextStyle(color: hc.onAnchor)),
                const SizedBox(height: 12),
                PillButton(label: 'Buka di app lain', icon: Icons.open_in_new_rounded, onPressed: () => _openOutside(path)),
              ]),
            ),
          );
        }
        final count = pages.data;
        if (count == null) return Center(child: CircularProgressIndicator(color: hc.onAnchor));
        return LayoutBuilder(builder: (context, box) {
          final width = (box.maxWidth * MediaQuery.devicePixelRatioOf(context)).clamp(600, 1800).round();
          return ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
              itemCount: count,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) => FutureBuilder<Uint8List?>(
                future: _rendered.putIfAbsent(i, () => pdfPage(path, i, width: width)),
                builder: (context, page) {
                  final bytes = page.data;
                  return Semantics(
                    label: 'Halaman ${i + 1} dari $count',
                    child: Container(
                      color: Colors.white,
                      constraints: const BoxConstraints(minHeight: 200),
                      child: bytes == null
                          ? const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
                          : Image.memory(bytes, fit: BoxFit.fitWidth, gaplessPlayback: true),
                    ),
                  );
                },
              ),
          );
        });
      },
    );
  }
}
