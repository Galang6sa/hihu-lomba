import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/templates.dart';
import 'card_screen.dart';
import 'widgets.dart';

/// Beranda: tugasku dan deadline terdekat dari semua tim, plus card yang di-pin.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  void _openCard(BuildContext context, String cardId) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => CardScreen(cardId: cardId)));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const SectionHeader('Tugasku'),
        Live<Rows>(
          stream: todayRepo.watchMyOpenTasks,
          builder: (context, rows) {
            if (rows.isEmpty) return const EmptyHint('Tidak ada tugas terbuka untukmu.');
            return Column(
              children: [
                for (final t in rows)
                  ListTile(
                    leading: const Icon(Icons.check_box_outline_blank),
                    title: Text(t['title'] as String),
                    subtitle: Text('${t['card_title']} · ${t['team_name'] ?? ''}'),
                    trailing: _DueChip(parseTime(t['due_at'])),
                    onTap: () => _openCard(context, t['card_id'] as String),
                  ),
              ],
            );
          },
        ),
        const SectionHeader('Deadline terdekat'),
        Live<Rows>(
          stream: todayRepo.watchUpcomingStages,
          builder: (context, rows) {
            if (rows.isEmpty) return const EmptyHint('Belum ada tahapan lomba yang bertanggal.');
            return Column(
              children: [
                for (final s in rows)
                  ListTile(
                    leading: const Icon(Icons.flag_outlined),
                    title: Text(s['title'] as String),
                    subtitle: Text(s['card_title'] as String? ?? ''),
                    trailing: _DueChip(parseTime(s['due_at'])),
                    onTap: () => _openCard(context, s['card_id'] as String),
                  ),
              ],
            );
          },
        ),
        const SectionHeader('Card yang di-pin'),
        Live<Rows>(
          stream: todayRepo.watchPinnedCards,
          builder: (context, rows) {
            if (rows.isEmpty) return const EmptyHint('Pin card lomba yang sedang jalan supaya muncul di sini.');
            return Column(
              children: [
                for (final c in rows)
                  ListTile(
                    leading: const Icon(Icons.push_pin_outlined),
                    title: Text(c['title'] as String),
                    subtitle: Text(
                      '${cardKindLabels[c['kind']] ?? ''} · ${cardStatusLabels[c['status']] ?? ''} · ${c['team_name'] ?? ''}',
                    ),
                    onTap: () => _openCard(context, c['id'] as String),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _DueChip extends StatelessWidget {
  const _DueChip(this.due);

  final DateTime? due;

  @override
  Widget build(BuildContext context) {
    final due = this.due;
    if (due == null) return const SizedBox.shrink();
    final isLate = due.isBefore(DateTime.now());
    final scheme = Theme.of(context).colorScheme;
    return Text(
      relativeDays(due),
      style: TextStyle(color: isLate ? scheme.error : scheme.onSurfaceVariant),
    );
  }
}
