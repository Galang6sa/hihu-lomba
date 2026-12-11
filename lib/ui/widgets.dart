import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';

/// Membangun tampilan dari stream data lokal. Stream dibuat sekali saja
/// (bukan di setiap build) supaya tidak berlangganan ulang terus-menerus.
class Live<T> extends StatefulWidget {
  const Live({super.key, required this.stream, required this.builder});

  final Stream<T> Function() stream;
  final Widget Function(BuildContext context, T data) builder;

  @override
  State<Live<T>> createState() => _LiveState<T>();
}

class _LiveState<T> extends State<Live<T>> {
  late final Stream<T> _stream = widget.stream();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<T>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: EmptyState(
              compact: true,
              pose: Pose.panik,
              who: Cast.koko,
              title: 'Gagal memuat data',
              message: '${snapshot.error}',
            ),
          );
        }
        // Tunggu hasil pertama. Setelah itu nilai null pun diteruskan ke builder
        // (mis. card yang belum tersinkron atau sudah dihapus).
        if (snapshot.connectionState == ConnectionState.waiting) return const DelayedSpinner();
        return widget.builder(context, snapshot.data as T);
      },
    );
  }
}

/// Pesan error yang bisa dibaca manusia (pesan RPC Supabase sudah berbahasa Indonesia).
String errorMessage(Object error) {
  if (error is PostgrestException) return error.message;
  if (error is AuthException) return error.message;
  if (error is FunctionException) {
    final details = error.details;
    if (details is Map && details['error'] != null) return details['error'].toString();
    return 'Server menolak permintaan (kode ${error.status}). Coba lagi saat online.';
  }
  if (error is StorageException) {
    final code = error.statusCode ?? '';
    if (code == '413' || error.message.toLowerCase().contains('size')) return 'Berkas terlalu besar (maksimal 20 MB).';
    if (code == '403' || code == '401') return 'Kamu tidak punya izin mengubah berkas di lomba ini.';
    if (code == '404') return 'Berkas tidak ditemukan di server. Mungkin sudah dihapus.';
    return 'Berkas gagal diproses: ${error.message}';
  }
  final text = error.toString();
  if (text.contains('SocketException') || text.contains('ClientException')) {
    return 'Tidak ada koneksi. Aksi ini butuh internet.';
  }
  return text.replaceFirst('Exception: ', '').replaceFirst('Bad state: ', '');
}

/// Menjalankan aksi dan menampilkan error-nya sebagai snackbar.
Future<bool> runAction(BuildContext context, Future<void> Function() action, {String? success}) async {
  try {
    await action();
    if (success != null && context.mounted) showMessage(context, success);
    return true;
  } catch (e) {
    if (context.mounted) showMessage(context, errorMessage(e));
    return false;
  }
}

/// Minta satu isian teks lewat sheet bawah. Mengembalikan null jika batal/kosong.
Future<String?> askText(
  BuildContext context, {
  required String title,
  String? message,
  String? hint,
  String? initial,
  String confirm = 'Simpan',
  int maxLines = 1,
  TextCapitalization capitalization = TextCapitalization.sentences,
  TextInputType? keyboardType,
}) async {
  final value = await showHihuSheet<String>(
    context,
    builder: (_) => _TextSheet(
      title: title,
      message: message,
      hint: hint,
      initial: initial,
      confirm: confirm,
      maxLines: maxLines,
      capitalization: capitalization,
      keyboardType: keyboardType,
    ),
  );
  final trimmed = value?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}

/// Isi sheet [askText]. Controller dimiliki widget ini supaya baru dibuang
/// setelah sheet benar-benar hilang (keyboard yang menutup memicu build ulang).
class _TextSheet extends StatefulWidget {
  const _TextSheet({
    required this.title,
    required this.message,
    required this.hint,
    required this.initial,
    required this.confirm,
    required this.maxLines,
    required this.capitalization,
    required this.keyboardType,
  });

  final String title;
  final String? message;
  final String? hint;
  final String? initial;
  final String confirm;
  final int maxLines;
  final TextCapitalization capitalization;
  final TextInputType? keyboardType;

  @override
  State<_TextSheet> createState() => _TextSheetState();
}

class _TextSheetState extends State<_TextSheet> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final single = widget.maxLines == 1;
    return SheetBody(
      title: widget.title,
      message: widget.message,
      children: [
        TextField(
          controller: _controller,
          autofocus: true,
          minLines: 1,
          maxLines: widget.maxLines,
          keyboardType: widget.keyboardType ?? (single ? TextInputType.text : TextInputType.multiline),
          textCapitalization: widget.capitalization,
          textInputAction: single ? TextInputAction.done : TextInputAction.newline,
          style: context.tt.bodyLarge,
          decoration: fieldDecoration(context, hint: widget.hint),
          onSubmitted: single ? (v) => Navigator.pop(context, v) : null,
        ),
      ],
      actions: [
        PillButton(
          label: widget.confirm,
          large: true,
          expand: true,
          onPressed: () => Navigator.pop(context, _controller.text),
        ),
      ],
    );
  }
}

/// Konfirmasi lewat sheet. Aksi berbahaya memakai tombol coral, dan konsekuensinya
/// ditulis jelas di [message].
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirm = 'Ya',
  bool danger = true,
  Pose? pose,
  Cast who = Cast.semi,
}) async {
  final result = await showHihuSheet<bool>(
    context,
    builder: (sheetContext) => SheetBody(
      leading: pose == null ? null : Mascot(pose, who: who, size: 96),
      title: title,
      message: message,
      actions: [
        PillButton(
          label: confirm,
          large: true,
          expand: true,
          kind: danger ? PillKind.danger : PillKind.primary,
          onPressed: () => Navigator.pop(sheetContext, true),
        ),
        PillButton(
          label: 'Batal',
          large: true,
          expand: true,
          kind: PillKind.soft,
          onPressed: () => Navigator.pop(sheetContext, false),
        ),
      ],
    ),
  );
  return result ?? false;
}
