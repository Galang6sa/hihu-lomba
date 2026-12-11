import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import 'flows.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';
import 'widgets.dart';

/// Daftar keputusan dari semua lomba satu tim, dikelompokkan per lomba.
class TeamDecisionsScreen extends StatelessWidget {
  const TeamDecisionsScreen({super.key, required this.teamId});

  final String teamId;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: Live<Rows>(
          stream: () => activityRepo.watchTeamDecisions(teamId),
          builder: (context, rows) {
            final groups = <String, List<Map<String, dynamic>>>{};
            for (final r in rows) {
              groups.putIfAbsent(r['card_id'] as String, () => []).add(r);
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
                ),
                const SizedBox(height: 14),
                Text('Keputusan tim', style: context.tt.displayLarge),
                const SizedBox(height: 6),
                Text('${rows.length} keputusan dari ${groups.length} lomba. Ketuk untuk membuka lombanya.',
                    style: context.tt.bodyLarge?.copyWith(color: hc.ink3)),
                const SizedBox(height: 10),
                if (rows.isEmpty)
                  const EmptyState(
                    pose: Pose.mikir,
                    who: Cast.heksa,
                    title: 'Belum ada keputusan',
                    message: 'Pilih jenis "Keputusan" saat menulis catatan di lomba supaya hasil rapat terkumpul di sini.',
                  ),
                for (final entry in groups.entries) ...[
                  SectionTitle(entry.value.first['card_title'] as String? ?? 'Lomba', count: entry.value.length),
                  for (final d in entry.value)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FlatCard(
                        padding: const EdgeInsets.all(14),
                        onTap: () => openCard(context, d['card_id'] as String),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          IconTile(d['pinned_at'] != null ? Icons.push_pin_rounded : Icons.gavel_rounded, tone: Tone.lavender, size: 36),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(d['body'] as String? ?? '', style: context.tt.bodyLarge),
                              const SizedBox(height: 4),
                              Text(
                                '${d['author_name'] ?? 'Anggota'} · ${formatDate(parseTime(d['created_at']))}',
                                style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                              ),
                            ]),
                          ),
                        ]),
                      ),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
