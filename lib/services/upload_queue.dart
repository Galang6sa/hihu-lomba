import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/backend.dart';
import '../data/errors.dart';
import '../data/repositories.dart';
import 'image_tools.dart';

/// Satu berkas yang menunggu terunggah.
class UploadJob {
  UploadJob({
    required this.id,
    required this.cardId,
    required this.teamId,
    required this.title,
    required this.fileName,
    required this.path,
    required this.size,
    this.mimeType,
    this.category = 'lampiran',
    this.taskId,
    this.folderId,
    this.thumb,
    this.error,
    this.running = false,
  });

  final String id;
  final String cardId;
  final String teamId;
  final String title;
  final String fileName;
  final String path;
  final int size;
  final String? mimeType;
  final String category;
  final String? taskId;
  final String? folderId;
  final String? thumb;

  /// Pesan kegagalan terakhir yang tidak akan hilang dengan mencoba ulang
  /// (mis. izin ditolak). Null = menunggu internet atau sedang jalan.
  String? error;
  bool running;

  Map<String, dynamic> toJson() => {
        'id': id,
        'card': cardId,
        'team': teamId,
        'title': title,
        'name': fileName,
        'path': path,
        'size': size,
        'mime': mimeType,
        'cat': category,
        'task': taskId,
        'folder': folderId,
        'thumb': thumb,
        'error': error,
      };

  static UploadJob? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'], card = raw['card'], team = raw['team'], path = raw['path'];
    if (id is! String || card is! String || team is! String || path is! String) return null;
    return UploadJob(
      id: id,
      cardId: card,
      teamId: team,
      title: raw['title'] as String? ?? 'Berkas',
      fileName: raw['name'] as String? ?? 'berkas',
      path: path,
      size: raw['size'] is int ? raw['size'] as int : 0,
      mimeType: raw['mime'] as String?,
      category: raw['cat'] as String? ?? 'lampiran',
      taskId: raw['task'] as String?,
      folderId: raw['folder'] as String?,
      thumb: raw['thumb'] as String?,
      error: raw['error'] as String?,
    );
  }
}

/// Antrean unggah: berkas disalin dulu ke HP, lalu dikirim satu per satu.
/// Tetap jalan walau layar asalnya ditutup, menunggu saat offline, dan
/// mencoba lagi otomatis saat sinkron tersambung. Antrean disimpan, jadi
/// berkas tidak hilang kalau app ditutup.
class UploadQueue {
  UploadQueue._();

  static const _setting = 'antrean_unggah';

  final jobs = ValueNotifier<List<UploadJob>>(const []);

  /// Dipanggil saat satu berkas selesai atau gagal permanen, untuk pesan di layar.
  void Function(UploadJob job, String? error)? onFinished;

  bool _loaded = false;
  bool _busy = false;
  StreamSubscription<Object?>? _status;
  Timer? _retry;

  Future<Directory> _dir() async {
    final dir = Directory(p.join((await getApplicationSupportDirectory()).path, 'antrean_unggah'));
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }

  Future<void> start() async {
    if (!_loaded) {
      _loaded = true;
      final raw = await accountRepo.getSetting(_setting);
      final list = <UploadJob>[];
      if (raw != null) {
        try {
          for (final item in jsonDecode(raw) as List) {
            final job = UploadJob.fromJson(item);
            if (job != null && File(job.path).existsSync()) list.add(job);
          }
        } catch (_) {}
      }
      jobs.value = list;
    }
    _status ??= db.statusStream.listen((s) {
      if (s.connected) unawaited(process());
    });
    _retry ??= Timer.periodic(const Duration(minutes: 2), (_) => unawaited(process()));
    unawaited(process());
  }

  Future<void> stop() async {
    await _status?.cancel();
    _status = null;
    _retry?.cancel();
    _retry = null;
  }

  List<UploadJob> forCard(String cardId, {String? folderId, bool anyFolder = false}) =>
      jobs.value.where((j) => j.cardId == cardId && (anyFolder || j.folderId == folderId)).toList();

  Future<void> _save() async {
    jobs.value = [...jobs.value];
    await accountRepo.setSetting(_setting, jsonEncode([for (final j in jobs.value) j.toJson()]));
  }

  /// Masukkan berkas ke antrean. Thumbnail gambar dibuat di sini supaya
  /// langsung tampil di daftar berkas.
  Future<void> enqueue({
    required String cardId,
    required String teamId,
    required String title,
    required String fileName,
    required Uint8List bytes,
    String? mimeType,
    String category = 'lampiran',
    String? taskId,
    String? folderId,
  }) async {
    if (bytes.length > maxUploadBytes) {
      throw StateError('File lebih dari 20 MB. Simpan di Google Drive lalu tempel link-nya.');
    }
    await start();
    final id = '${DateTime.now().microsecondsSinceEpoch}';
    final file = File(p.join((await _dir()).path, '$id-${fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_')}'));
    await file.writeAsBytes(bytes, flush: true);
    final isImage = (mimeType ?? '').startsWith('image/') ||
        RegExp(r'\.(jpe?g|png|webp|heic)$', caseSensitive: false).hasMatch(fileName);
    final thumb = isImage ? await makeThumb(bytes) : null;
    jobs.value = [
      ...jobs.value,
      UploadJob(
        id: id,
        cardId: cardId,
        teamId: teamId,
        title: title,
        fileName: fileName,
        path: file.path,
        size: bytes.length,
        mimeType: mimeType,
        category: category,
        taskId: taskId,
        folderId: folderId,
        thumb: thumb,
      ),
    ];
    await _save();
    unawaited(process());
  }

  Future<void> retry(String id) async {
    for (final j in jobs.value) {
      if (j.id == id) j.error = null;
    }
    await _save();
    unawaited(process());
  }

  Future<void> cancel(String id) async {
    final keep = <UploadJob>[];
    for (final j in jobs.value) {
      if (j.id == id) {
        try {
          File(j.path).deleteSync();
        } catch (_) {}
      } else {
        keep.add(j);
      }
    }
    jobs.value = keep;
    await _save();
  }

  Future<void> process() async {
    if (_busy || currentUserId == null) return;
    _busy = true;
    try {
      while (true) {
        UploadJob? next;
        for (final j in jobs.value) {
          if (j.error == null) {
            next = j;
            break;
          }
        }
        if (next == null) break;
        next.running = true;
        jobs.value = [...jobs.value];
        try {
          final bytes = await File(next.path).readAsBytes();
          await fileRepo.upload(
            cardId: next.cardId,
            teamId: next.teamId,
            title: next.title,
            fileName: next.fileName,
            bytes: bytes,
            mimeType: next.mimeType,
            category: next.category,
            taskId: next.taskId,
            folderId: next.folderId,
            thumbData: next.thumb,
          );
          try {
            File(next.path).deleteSync();
          } catch (_) {}
          jobs.value = [for (final j in jobs.value) if (j.id != next.id) j];
          await _save();
          onFinished?.call(next, null);
        } catch (e) {
          next.running = false;
          if (_isNetwork(e)) {
            // Tunggu internet; dicoba lagi saat sinkron tersambung.
            jobs.value = [...jobs.value];
            break;
          }
          next.error = friendlyError(e);
          await _save();
          onFinished?.call(next, next.error);
        }
      }
    } finally {
      _busy = false;
    }
  }

  static bool _isNetwork(Object e) {
    final text = '$e'.toLowerCase();
    return e is SocketException ||
        e is TimeoutException ||
        e is HttpException ||
        text.contains('socket') ||
        text.contains('failed host lookup') ||
        text.contains('connection') ||
        text.contains('network') ||
        text.contains('timed out');
  }
}

final uploadQueue = UploadQueue._();
