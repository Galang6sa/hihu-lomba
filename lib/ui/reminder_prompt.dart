import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../services/reminders.dart';
import 'mascot.dart';
import 'widgets.dart';

const _askedKey = 'izin_notifikasi_ditanya';

/// Meminta izin notifikasi sekali saja, dengan alasan yang jelas: setelah
/// masuk (home_shell.dart), atau saat memasang deadline kalau sebelumnya terlewat.
Future<void> askReminderPermissionOnce(BuildContext context) async {
  if ((await accountRepo.getSetting(settingReminders)) == 'mati') return;
  if ((await accountRepo.getSetting(_askedKey)) == '1') return;
  if (await notificationsAllowed()) return;
  await accountRepo.setSetting(_askedKey, '1');
  if (!context.mounted) return;
  final ok = await confirmDialog(
    context,
    title: 'Nyalakan notifikasi?',
    message: 'Supaya kamu tahu saat ditugaskan, disebut di catatan, dan sehari sebelum tenggat. '
        'Tiap jenis bisa dimatikan sendiri di Profil > Cek notifikasi.',
    confirm: 'Nyalakan',
    danger: false,
    pose: Pose.halo,
    who: Cast.heksa,
  );
  if (!ok) return;
  await requestNotificationPermission();
  await rescheduleReminders();
}
