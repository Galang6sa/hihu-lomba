import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import 'flows.dart';
import 'kit.dart';
import 'mascot.dart';
import 'parts.dart';
import 'theme.dart';
import 'widgets.dart';

/// Tab "Lomba": semua card dari semua tim dalam satu daftar.
/// Bawaannya hanya yang aktif (Pareto: itu yang dibuka setiap hari); yang lain
/// lewat filter yang sedikit pilihannya (Hick's Law).
class CardsScreen extends StatefulWidget {
  const CardsScreen({super.key});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

enum _Filter { aktif, berjalan, persiapan, diincar, selesai, arsip }

const _filterLabels = {
  _Filter.aktif: 'Aktif',
  _Filter.berjalan: 'Berjalan',
  _Filter.persiapan: 'Persiapan',
  _Filter.diincar: 'Diincar',
  _Filter.selesai: 'Selesai',
  _Filter.arsip: 'Arsip',
};

bool _matches(Map<String, dynamic> c, _Filter f) {
  final archived = c['archived_at'] != null;
  final status = c['status'] as String?;
  return switch (f) {
    _Filter.aktif => !archived && status != 'selesai',
    _Filter.arsip => archived,
    _Filter.berjalan => !archived && status == 'berjalan',
    _Filter.persiapan => !archived && status == 'persiapan',
    _Filter.diincar => !archived && status == 'diincar',
    _Filter.selesai => !archived && status == 'selesai',
  };
}

/// Urutan status di filter "Aktif": yang paling mendesak dulu.
const _statusOrder = ['berjalan', 'persiapan', 'diincar'];

class _CardsScreenState extends State<CardsScreen> {
  _Filter _filter = _Filter.aktif;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: AppearScope(
        child: Live<Rows>(
          stream: cardRepo.watchAllCards,
          builder: (context, all) {
            final active = all.where((c) => _matches(c, _Filter.aktif)).length;
            final teams = all.map((c) => c['team_id']).toSet().length;
            final list = all.where((c) => _matches(c, _filter)).toList();
            final children = <Widget>[];
            if (_filter == _Filter.aktif) {
              // Dikelompokkan per status, berjalan di atas.
              for (final status in _statusOrder) {
                final group = list.where((c) => c['status'] == status).toList()
                  ..sort((a, b) => _dueKey(a).compareTo(_dueKey(b)));
                if (group.isEmpty) continue;
                children.add(SectionTitle(cardStatusLabels[status] ?? status, count: group.length, top: 18));
                for (final c in group) {
                  children.add(Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Appear(index: children.length, child: CompetitionCard(card: c, onTap: () => openCard(context, c['id'] as String))),
                  ));
                }
              }
            } else {
              children.add(const SizedBox(height: 14));
              for (final c in list) {
                children.add(Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Appear(index: children.length, child: CompetitionCard(card: c, onTap: () => openCard(context, c['id'] as String))),
                ));
              }
            }

            return ListView(
              padding: const EdgeInsets.only(top: 8, bottom: hNavClearance),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: hPage),
                  child: Appear(
                    index: 0,
                    child: ScreenTitle(
                      'Lomba',
                      subtitle: all.isEmpty ? 'Belum ada lomba' : '$active aktif dari $teams tim',
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (all.isNotEmpty)
                  PillRow(children: [
                    for (final f in _Filter.values)
                      ChoicePill(
                        label: _filterLabels[f]!,
                        count: all.where((c) => _matches(c, f)).length,
                        selected: _filter == f,
                        onTap: () => setState(() => _filter = f),
                      ),
                  ]),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: hPage),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (all.isEmpty)
                        EmptyState(
                          pose: Pose.mikir,
                          who: Cast.koko,
                          title: 'Belum ada lomba',
                          message: 'Tambahkan lomba yang sedang diincar. Tahap, tugas, dan persyaratannya dibuat otomatis.',
                          action: PillButton(
                            label: 'Card lomba baru',
                            icon: Icons.add_rounded,
                            kind: PillKind.accent,
                            onPressed: () => startNewCard(context),
                          ),
                        )
                      else if (list.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: EmptyState(
                            compact: true,
                            pose: _filter == _Filter.selesai ? Pose.juara : Pose.tidur,
                            who: Cast.koko,
                            title: 'Kosong',
                            message: 'Belum ada lomba dengan status "${_filterLabels[_filter]}".',
                          ),
                        )
                      else
                        ...children,
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Tahap bertanggal paling dekat di atas; tanpa tanggal di bawah.
  String _dueKey(Map<String, dynamic> c) => (c['next_due'] as String?) ?? '9999';
}
