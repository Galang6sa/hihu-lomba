import 'dart:async';

import 'package:flutter/material.dart';

import '../data/repositories.dart';
import 'flows.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';

/// Cari lomba, tugas, catatan, berkas, dan folder. Jalan offline (database HP).
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController();
  Timer? _debounce;
  Rows _results = const [];
  bool _searched = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _changed(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () async {
      final rows = await searchRepo.search(text);
      if (mounted) {
        setState(() {
          _results = rows;
          _searched = text.trim().length >= 2;
        });
      }
    });
  }

  static const _types = {
    'lomba': ('Lomba', Icons.emoji_events_rounded, Tone.blue),
    'tugas': ('Tugas', Icons.task_alt_rounded, Tone.lime),
    'catatan': ('Catatan', Icons.sticky_note_2_rounded, Tone.lavender),
    'berkas': ('Berkas', Icons.description_rounded, Tone.lavender),
    'folder': ('Folder', Icons.folder_rounded, Tone.neutral),
  };

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 8),
            child: Row(children: [
              CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _query,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  style: context.tt.bodyLarge,
                  decoration: fieldDecoration(context, hint: 'Cari lomba, tugas, catatan, berkas…', prefixIcon: const Icon(Icons.search_rounded)),
                  onChanged: _changed,
                ),
              ),
            ]),
          ),
          Expanded(
            child: !_searched
                ? ListView(padding: const EdgeInsets.all(hPage), children: const [
                    EmptyState(
                      pose: Pose.mikir,
                      who: Cast.heksa,
                      compact: true,
                      title: 'Cari apa saja',
                      message: 'Ketik minimal 2 huruf. Pencarian jalan tanpa sinyal.',
                    ),
                  ])
                : _results.isEmpty
                    ? ListView(padding: const EdgeInsets.all(hPage), children: const [
                        EmptyState(pose: Pose.tidur, who: Cast.koko, compact: true, title: 'Tidak ketemu', message: 'Coba kata lain.'),
                      ])
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40),
                        itemCount: _results.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final r = _results[i];
                          final type = _types[r['type']] ?? ('Hasil', Icons.search_rounded, Tone.neutral);
                          return FlatCard(
                            padding: const EdgeInsets.all(12),
                            radius: 20,
                            onTap: () => openCard(context, r['card_id'] as String),
                            child: Row(children: [
                              IconTile(type.$2, tone: type.$3, size: 40),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(r['title'] as String? ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
                                  Text(
                                    [type.$1, if ((r['detail'] as String? ?? '').isNotEmpty) r['detail'] as String].join(' · '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                                  ),
                                ]),
                              ),
                            ]),
                          );
                        },
                      ),
          ),
        ]),
      ),
    );
  }
}
