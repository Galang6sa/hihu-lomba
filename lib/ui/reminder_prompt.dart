import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../services/reminders.dart';
import 'mascot.dart';
import 'widgets.dart';

const _askedKey = 'izin_notifikasi_ditanya';

/// Meminta izin notifikasi sekali saja, tepat setelah pengguna memasang
/// deadline pertama (izin diminta saat dibutuhkan, dengan alasan yang jelas).
Future<void> askReminderPermissionOnce(BuildContext context) async {
  if ((await accountRepo.getSetting(settingReminders)) == 'mati') return;
  if ((await accountRepo.getSetting(_askedKey)) == '1') return;
  if (await notificationsAllowed()) return;
  await accountRepo.setSetting(_askedKey, '1');
  if (!context.mounted) return;
  final ok = await confirmDialog(
    context,
    title: 'Ingatkan sebelum deadline?',
    message: 'Hihu Lomba bisa mengirim pengingat H-1 dan hari-H untuk tugasmu dan tahap lomba. '
        'Izinkan notifikasi supaya pengingatnya muncul. Bisa diubah kapan saja di Akun.',
    confirm: 'Izinkan',
    danger: false,
    pose: Pose.halo,
    who: Cast.heksa,
  );
  if (!ok) return;
  await requestNotificationPermission();
  await rescheduleReminders();
}
