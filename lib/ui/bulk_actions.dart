import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import '../services/links.dart';
import 'flows.dart';
import 'kit.dart';
import 'lomba_extras.dart';
import 'mascot.dart';
import 'selection.dart';
import 'theme.dart';
import 'widgets.dart';

/// Aksi mode pilih (tahan lama) untuk lomba, tim, dan anggota.

typedef Rec = Map<String, dynamic>;

bool _truthy(Object? v) => v == true || v == 1;

/// Menjalankan [action] untuk tiap item; berhenti di error pertama.
Future<bool> _each(BuildContext context, List<Rec> items, Future<void> Function(Rec item) action, {String? success}) =>
    runAction(context, () async {
      for (final item in items) {
        await action(item);
      }
    }, success: success);

String _count(List<Rec> items, String noun) => items.length == 1 ? '"${items.first['title'] ?? items.first['name']}"' : '${items.length} $noun';

// ---------------------------------------------------------------------------
// Lomba
// ---------------------------------------------------------------------------

List<SelectAction<Rec>> lombaActions() {
  bool writable(List<Rec> items) => items.every((c) => c['my_role'] != 'pembimbing');
  bool allArchived(List<Rec> items) => items.every((c) => c['archived_at'] != null);
  bool allPinned(List<Rec> items) => items.every((c) => _truthy(c['pinned']));

  return [
    SelectAction(
      label: 'Sematkan di Hari ini',
      icon: Icons.push_pin_rounded,
      tone: Tone.lime,
      when: (items) => !allPinned(items),
      run: (context, items) => _each(context, items, (c) => cardRepo.setPinned(c['id'] as String, c['team_id'] as String, true),
          success: 'Disematkan di Hari ini'),
    ),
    SelectAction(
      label: 'Lepas sematan',
      icon: Icons.push_pin_outlined,
      when: allPinned,
      run: (context, items) => _each(context, items, (c) => cardRepo.setPinned(c['id'] as String, c['team_id'] as String, false)),
    ),
    SelectAction(
      label: 'Arsipkan',
      icon: Icons.archive_rounded,
      when: (items) => writable(items) && items.every((c) => c['archived_at'] == null),
      run: (context, items) async {
        final ok = await _each(context, items, (c) => cardRepo.setArchived(c['id'] as String, true));
        if (ok && context.mounted) {
          showMessage(context, '${_count(items, 'lomba')} diarsipkan', actionLabel: 'Batal', onAction: () async {
            for (final c in items) {
              await cardRepo.setArchived(c['id'] as String, false);
            }
          });
        }
        return ok;
      },
    ),
    SelectAction(
      label: 'Keluarkan dari arsip',
      icon: Icons.unarchive_rounded,
      when: (items) => writable(items) && allArchived(items),
      run: (context, items) =>
          _each(context, items, (c) => cardRepo.setArchived(c['id'] as String, false), success: 'Kembali ke daftar aktif'),
    ),
    SelectAction(
      label: 'Pindahkan ke sampah',
      icon: Icons.delete_outline_rounded,
      danger: true,
      when: (items) => items.every((c) => _truthy(c['i_lead'])),
      run: (context, items) async {
        final ok = await confirmDialog(
          context,
          title: 'Pindahkan ${_count(items, 'lomba')} ke sampah?',
          message: 'Bisa dipulihkan dari Tempat sampah di halaman tim selama 30 hari.',
          confirm: 'Pindahkan',
          pose: Pose.panik,
          who: Cast.koko,
        );
        if (!ok || !context.mounted) return false;
        final done = await _each(context, items, (c) => cardRepo.moveToTrash(c['id'] as String));
        if (done && context.mounted) {
          showMessage(context, '${_count(items, 'lomba')} di tempat sampah', actionLabel: 'Batal', onAction: () async {
            for (final c in items) {
              await cardRepo.restoreFromTrash(c['id'] as String);
            }
          });
        }
        return done;
      },
    ),
    SelectAction(
      label: 'Ubah status',
      icon: Icons.flag_rounded,
      tone: Tone.blue,
      when: (items) => writable(items) && items.every((c) => c['archived_at'] == null),
      run: (context, items) async {
        final status = await showOptionsSheet<String>(
          context,
          title: 'Status ${_count(items, 'lomba')}',
          message: 'Untuk menandai selesai beserta hasilnya, buka lombanya.',
          options: const [
            SheetOption('diincar', 'Diincar', Icons.visibility_rounded, tone: Tone.lavender),
            SheetOption('persiapan', 'Persiapan', Icons.construction_rounded, tone: Tone.blue),
            SheetOption('berjalan', 'Berjalan', Icons.directions_run_rounded, tone: Tone.lime),
          ],
        );
        if (status == null || !context.mounted) return false;
        return _each(context, items, (c) => cardRepo.setStatus(c['id'] as String, status),
            success: 'Status diubah ke ${cardStatusLabels[status] ?? status}');
      },
    ),
    SelectAction(
      label: 'Buka',
      icon: Icons.open_in_new_rounded,
      single: true,
      run: (context, items) async {
        await openCard(context, items.first['id'] as String);
        return true;
      },
    ),
    SelectAction(
      label: 'Bagikan ringkasan ke WA',
      icon: Icons.send_rounded,
      single: true,
      run: (context, items) async {
        await shareLombaSummary(context, items.first['id'] as String);
        return true;
      },
    ),
    SelectAction(
      label: 'Duplikat untuk tahun depan',
      icon: Icons.copy_all_rounded,
      single: true,
      when: (items) => items.first['my_role'] == 'anggota',
      run: (context, items) async {
        final id = await duplicateLombaFlow(context, cardId: items.first['id'] as String, title: items.first['title'] as String? ?? 'Lomba');
        if (id != null && context.mounted) await openCard(context, id);
        return true;
      },
    ),
  ];
}

// ---------------------------------------------------------------------------
// Tim
// ---------------------------------------------------------------------------

List<SelectAction<Rec>> teamActions() {
  bool leader(List<Rec> items) => items.every((t) => t['role'] == 'ketua');
  return [
    SelectAction(
      label: 'Ganti nama tim',
      icon: Icons.edit_rounded,
      single: true,
      when: leader,
      run: (context, items) async {
        final t = items.first;
        final name = await askText(context, title: 'Ganti nama tim', initial: t['name'] as String?, confirm: 'Simpan');
        if (name == null || !context.mounted) return false;
        return runAction(context, () => teamRepo.rename(t['id'] as String, name), success: 'Nama tim diganti');
      },
    ),
    SelectAction(
      label: 'Ganti logo',
      icon: Icons.image_rounded,
      single: true,
      when: leader,
      run: (context, items) async {
        final t = items.first;
        await logoFlow(context, hasLogo: t['logo_data'] != null, save: (data) => lombaExtras.setTeamLogo(t['id'] as String, data));
        return true;
      },
    ),
    SelectAction(
      label: 'Bubarkan tim',
      icon: Icons.delete_forever_rounded,
      danger: true,
      single: true,
      when: leader,
      run: (context, items) async {
        await disbandTeamFlow(context, teamId: items.first['id'] as String, name: items.first['name'] as String? ?? '');
        return true;
      },
    ),
    SelectAction(
      label: 'Kirim undangan lewat WA',
      icon: Icons.send_rounded,
      single: true,
      run: (context, items) async {
        final t = items.first;
        final ok = await shareToWhatsApp(inviteMessage(what: 'tim ${t['name']}', codeOrToken: t['join_code'] as String? ?? ''));
        if (!ok && context.mounted) showMessage(context, 'WhatsApp tidak bisa dibuka');
        return true;
      },
    ),
    SelectAction(
      label: 'Salin kode tim',
      icon: Icons.content_copy_rounded,
      single: true,
      run: (context, items) async {
        await Clipboard.setData(ClipboardData(text: items.first['join_code'] as String? ?? ''));
        if (context.mounted) showMessage(context, 'Kode tim disalin');
        return true;
      },
    ),
    SelectAction(
      label: 'Keluar dari tim',
      icon: Icons.logout_rounded,
      danger: true,
      run: (context, items) async {
        final ok = await confirmDialog(
          context,
          title: 'Keluar dari ${_count(items, 'tim')}?',
          message: 'Kamu tidak bisa melihat lomba tim itu lagi sampai bergabung kembali.',
          confirm: 'Keluar',
          pose: Pose.panik,
          who: Cast.semi,
        );
        if (!ok || !context.mounted) return false;
        return _each(context, items, (t) => teamRepo.leaveTeam(t['id'] as String), success: 'Kamu sudah keluar');
      },
    ),
  ];
}

/// Membubarkan tim: dua lapis konfirmasi, yang kedua mengetik nama tim.
/// Mengembalikan true jika tim benar-benar dibubarkan.
Future<bool> disbandTeamFlow(BuildContext context, {required String teamId, required String name}) async {
  final sure = await confirmDialog(
    context,
    title: 'Bubarkan tim "$name"?',
    message: 'Semua lomba, tugas, catatan, polling, folder, dan berkas tim ini terhapus permanen untuk semua anggota. '
        'Tidak bisa dibatalkan. Kalau hanya ingin berhenti, pilih "Keluar dari tim".',
    confirm: 'Lanjut',
    pose: Pose.panik,
    who: Cast.semi,
  );
  if (!sure || !context.mounted) return false;
  final typed = await askText(
    context,
    title: 'Ketik nama tim',
    message: 'Ketik "$name" untuk membubarkan tim. Butuh internet.',
    hint: name,
    confirm: 'Bubarkan permanen',
    capitalization: TextCapitalization.none,
  );
  if (typed == null || !context.mounted) return false;
  if (typed.trim().toLowerCase() != name.trim().toLowerCase()) {
    showMessage(context, 'Nama tim tidak cocok. Tim tidak dibubarkan.');
    return false;
  }
  final ok = await runAction(context, () => teamRepo.disband(teamId, typed));
  if (ok && context.mounted) {
    HapticFeedback.heavyImpact();
    showMessage(context, 'Tim "$name" dibubarkan');
  }
  return ok;
}

// ---------------------------------------------------------------------------
// Anggota tim (untuk ketua)
// ---------------------------------------------------------------------------

List<SelectAction<Rec>> memberActions(String teamId) => [
      SelectAction(
        label: 'Jadikan ketua',
        icon: Icons.star_rounded,
        tone: Tone.lime,
        single: true,
        when: (items) => items.first['role'] != 'ketua',
        run: (context, items) => runAction(
          context,
          () => teamRepo.setMemberRole(teamId, items.first['user_id'] as String, 'ketua'),
          success: '${items.first['display_name'] ?? 'Anggota'} sekarang ketua',
        ),
      ),
      SelectAction(
        label: 'Jadikan anggota biasa',
        icon: Icons.star_border_rounded,
        single: true,
        when: (items) => items.first['role'] == 'ketua',
        run: (context, items) => runAction(context, () => teamRepo.setMemberRole(teamId, items.first['user_id'] as String, 'anggota')),
      ),
      SelectAction(
        label: 'Keluarkan dari tim',
        icon: Icons.person_remove_rounded,
        danger: true,
        run: (context, items) async {
          final who = items.length == 1 ? (items.first['display_name'] as String? ?? 'anggota') : '${items.length} anggota';
          final ok = await confirmDialog(
            context,
            title: 'Keluarkan $who?',
            message: 'Tugasnya yang belum selesai menjadi belum ditugaskan. Catatannya tetap tersimpan.',
            confirm: 'Keluarkan',
          );
          if (!ok || !context.mounted) return false;
          return _each(context, items, (m) => teamRepo.removeMember(teamId, m['user_id'] as String));
        },
      ),
    ];
