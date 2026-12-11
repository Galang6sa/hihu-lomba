import 'dart:io';

import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import 'kit.dart';
import 'lomba_files.dart';
import 'mascot.dart';
import 'theme.dart';
import 'widgets.dart';

/// Galeri foto dokumentasi: satu lomba ([cardId]) atau semua lomba satu tim.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key, this.cardId, required this.teamId, this.canUpload = false, this.title});

  final String? cardId;
  final String teamId;
  final bool canUpload;
  final String? title;

  Future<void> _upload(BuildContext context) async {
    final id = cardId;
    if (id == null) return;
    final folderId = await folderRepo.ensureRoot(cardId: id, teamId: teamId, name: 'Dokumentasi');
    if (!context.mounted) return;
    await photoUploadFlow(context, cardId: id, teamId: teamId, folderId: folderId);
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: Live<Rows>(
          stream: () => folderRepo.watchPhotos(cardId: cardId, teamId: cardId == null ? teamId : null),
          builder: (context, photos) => CustomScrollView(slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 0),
              sliver: SliverToBoxAdapter(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
                    const Spacer(),
                    if (canUpload && cardId != null)
                      PillButton(
                        label: 'Unggah foto',
                        icon: Icons.add_photo_alternate_rounded,
                        kind: PillKind.accent,
                        onPressed: () => _upload(context),
                      ),
                  ]),
                  const SizedBox(height: 14),
                  Text(title ?? 'Galeri', style: context.tt.displayLarge),
                  const SizedBox(height: 4),
                  Text(
                    photos.isEmpty
                        ? 'Foto dokumentasi lomba tampil di sini.'
                        : '${photos.length} foto · dikecilkan otomatis saat diunggah',
                    style: context.tt.bodyMedium?.copyWith(color: hc.ink3),
                  ),
                  const SizedBox(height: 16),
                  if (photos.isEmpty)
                    EmptyState(
                      pose: Pose.senang,
                      who: Cast.koko,
                      title: 'Belum ada foto',
                      message: canUpload && cardId != null
                          ? 'Unggah foto kegiatan, poster, atau momen pengumuman. Masuk ke folder Dokumentasi.'
                          : 'Foto dari setiap lomba tim akan dikumpulkan di sini.',
                    ),
                ]),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(hPage, 0, hPage, 40),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 6, crossAxisSpacing: 6),
                delegate: SliverChildBuilderDelegate(
                  (context, i) => Pressable(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(builder: (_) => _PhotoViewer(photos: photos, initial: i)),
                    ),
                    semanticLabel: 'Foto ${photos[i]['title']}',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: PhotoImage(photo: photos[i], thumbnail: true),
                    ),
                  ),
                  childCount: photos.length,
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Foto dari salinan offline, atau dari Storage lewat link sementara.
class PhotoImage extends StatefulWidget {
  const PhotoImage({super.key, required this.photo, this.thumbnail = false, this.fit = BoxFit.cover});

  final Map<String, dynamic> photo;
  final bool thumbnail;
  final BoxFit fit;

  @override
  State<PhotoImage> createState() => _PhotoImageState();
}

class _PhotoImageState extends State<PhotoImage> {
  // Link sementara berlaku 10 menit; disimpan 8 menit supaya tidak diminta ulang terus.
  static final _urls = <String, (String, DateTime)>{};
  Future<String>? _url;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(PhotoImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photo['id'] != widget.photo['id']) _resolve();
  }

  void _resolve() {
    final path = widget.photo['storage_path'] as String?;
    if (widget.photo['local_path'] != null || path == null) {
      _url = null;
      return;
    }
    final cached = _urls[path];
    if (cached != null && DateTime.now().difference(cached.$2) < const Duration(minutes: 8)) {
      _url = Future.value(cached.$1);
      return;
    }
    _url = fileRepo.signedUrl(path).then((u) {
      _urls[path] = (u, DateTime.now());
      return u;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final cache = widget.thumbnail ? 360 : null;
    Widget broken() => Container(
          color: hc.muted,
          alignment: Alignment.center,
          child: Icon(Icons.image_not_supported_rounded, color: hc.ink3),
        );
    final local = widget.photo['local_path'] as String?;
    if (local != null) {
      return Image.file(File(local), fit: widget.fit, cacheWidth: cache, errorBuilder: (_, __, ___) => broken());
    }
    final future = _url;
    if (future == null) return broken();
    return FutureBuilder<String>(
      future: future,
      builder: (context, snap) {
        if (snap.hasError) return broken();
        if (!snap.hasData) return Container(color: hc.muted);
        return Image.network(
          snap.data!,
          fit: widget.fit,
          cacheWidth: cache,
          errorBuilder: (_, __, ___) => broken(),
          loadingBuilder: (context, child, progress) => progress == null ? child : Container(color: hc.muted),
        );
      },
    );
  }
}

class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer({required this.photos, required this.initial});

  final Rows photos;
  final int initial;

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final _controller = PageController(initialPage: widget.initial);
  late int _index = widget.initial;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photo = widget.photos[_index];
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        PageView.builder(
          controller: _controller,
          itemCount: widget.photos.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (context, i) => InteractiveViewer(
            maxScale: 4,
            child: Center(child: PhotoImage(photo: widget.photos[i], fit: BoxFit.contain)),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
            child: Row(children: [
              CircleIconButton(
                icon: Icons.close_rounded,
                tooltip: 'Tutup',
                background: Colors.white.withValues(alpha: 0.14),
                foreground: Colors.white,
                onPressed: () => Navigator.maybePop(context),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(photo['title'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: context.tt.titleSmall?.copyWith(color: Colors.white)),
                  Text(
                    [
                      if (photo['card_title'] != null) photo['card_title'] as String,
                      formatDate(parseTime(photo['created_at'])),
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.tt.bodySmall?.copyWith(color: Colors.white70),
                  ),
                ]),
              ),
              CircleIconButton(
                icon: Icons.download_for_offline_rounded,
                tooltip: 'Simpan offline',
                background: Colors.white.withValues(alpha: 0.14),
                foreground: Colors.white,
                onPressed: photo['local_path'] != null ? null : () => saveOffline(context, photo),
              ),
            ]),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 24,
          child: SafeArea(
            top: false,
            child: Text('${_index + 1} / ${widget.photos.length}',
                textAlign: TextAlign.center, style: context.tt.labelLarge?.copyWith(color: Colors.white70)),
          ),
        ),
      ]),
    );
  }
}
