import 'package:flutter/material.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import 'kit.dart';
import 'parts.dart';
import 'theme.dart';
import 'widgets.dart';

/// Kartu profil anggota: foto, peran, beban kerja, dan prestasi bersama tim.
Future<void> showMemberCard(BuildContext context, {required String userId, String? teamId}) => showHihuSheet<void>(
      context,
      builder: (sheetContext) => Live<Map<String, dynamic>?>(
        stream: () => peopleRepo.watchMember(userId, teamId),
        builder: (context, m) {
          final hc = context.hc;
          if (m == null) return const SheetBody(title: 'Profil belum tersinkron');
          final name = m['display_name'] as String? ?? 'Anggota';
          final role = m['team_role'] as String?;
          final me = userId == currentUserId;
          Widget stat(String value, String label, Tone tone) => Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: hc.tone(tone).soft, borderRadius: BorderRadius.circular(20)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(value, style: context.tt.displaySmall?.copyWith(color: hc.tone(tone).ink)),
                    Text(label, style: context.tt.labelMedium?.copyWith(color: hc.tone(tone).ink)),
                  ]),
                ),
              );
          return SheetBody(
            leading: _Photo(url: m['avatar_url'] as String?, name: name),
            title: me ? '$name (kamu)' : name,
            message: role == null ? null : (role == 'ketua' ? 'Ketua tim' : 'Anggota tim'),
            children: [
              Row(children: [
                stat('${asInt(m['open_tasks'])}', 'tugas aktif', Tone.blue),
                const SizedBox(width: 8),
                stat('${asInt(m['done_tasks'])}', 'tugas selesai', Tone.lime),
                const SizedBox(width: 8),
                stat('${asInt(m['lomba_count'])}', 'lomba', Tone.lavender),
              ]),
              Live<Rows>(
                stream: () => peopleRepo.watchMemberWins(userId, teamId),
                builder: (context, wins) => wins.isEmpty
                    ? const SizedBox.shrink()
                    : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        const SectionTitle('Prestasi bersama tim', top: 18),
                        SizedBox(
                          height: 150,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: wins.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 8),
                            itemBuilder: (context, i) {
                              final w = wins[i];
                              final juara = w['result'] == 'juara';
                              return Stamp(
                                width: 110,
                                label: juara ? 'Juara${w['result_rank'] == null ? '' : ' ${w['result_rank']}'}' : 'Finalis',
                                caption: w['title'] as String? ?? '',
                                icon: juara ? Icons.emoji_events_rounded : Icons.military_tech_rounded,
                                tone: juara ? Tone.lime : Tone.lavender,
                              );
                            },
                          ),
                        ),
                      ]),
              ),
            ],
          );
        },
      ),
    );

class _Photo extends StatelessWidget {
  const _Photo({required this.url, required this.name});

  final String? url;
  final String name;

  @override
  Widget build(BuildContext context) {
    final u = url;
    if (u == null || u.isEmpty) return Avatar(name, size: 84);
    return ClipOval(
      child: Image.network(
        u,
        width: 84,
        height: 84,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Avatar(name, size: 84),
      ),
    );
  }
}
