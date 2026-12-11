import 'dart:async';

import 'package:flutter/material.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import 'widgets.dart';

/// Menangkap teks yang dibagikan dari aplikasi lain (mis. WhatsApp:
/// tahan pesan > Bagikan > Hihu Lomba) lalu membuka layar "Simpan ke card".
///
/// Bekerja baik saat app sedang terbuka (stream) maupun saat app dibuka
/// karena dibagikan (initial media).
class ShareIntake extends StatefulWidget {
  const ShareIntake({super.key, required this.child});

  final Widget child;

  @override
  State<ShareIntake> createState() => _ShareIntakeState();
}

class _ShareIntakeState extends State<ShareIntake> {
  StreamSubscription<List<SharedMediaFile>>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = ReceiveSharingIntent.instance.getMediaStream().listen(_handle);
    ReceiveSharingIntent.instance.getInitialMedia().then(_handle);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _handle(List<SharedMediaFile> items) {
    // Untuk teks dan link, isi dibawa di field `path`.
    final texts = items
        .where((f) => f.type.name == 'text' || f.type.name == 'url')
        .map((f) => f.path.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    ReceiveSharingIntent.instance.reset();
    if (texts.isEmpty || !mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ShareToCardScreen(text: texts.join('\n\n'))),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class ShareToCardScreen extends StatefulWidget {
  const ShareToCardScreen({super.key, required this.text});

  final String text;

  @override
  State<ShareToCardScreen> createState() => _ShareToCardScreenState();
}

class _ShareToCardScreenState extends State<ShareToCardScreen> {
  late final _body = TextEditingController(text: widget.text);
  String _kind = 'catatan';
  String? _cardId;
  String? _teamId;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final cardId = _cardId;
    final teamId = _teamId;
    if (cardId == null || teamId == null) {
      showMessage(context, 'Pilih card lomba dulu');
      return;
    }
    final ok = await runAction(
      context,
      () => noteRepo.addNote(cardId: cardId, teamId: teamId, kind: _kind, body: _body.text),
      success: 'Tersimpan di card',
    );
    if (ok && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simpan ke card'),
        actions: [TextButton(onPressed: _save, child: const Text('Simpan'))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final kind in const ['catatan', 'keputusan'])
                ChoiceChip(
                  label: Text(noteKindLabels[kind]!),
                  selected: _kind == kind,
                  onSelected: (_) => setState(() => _kind = kind),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _body,
            minLines: 3,
            maxLines: 10,
            decoration: const InputDecoration(
              labelText: 'Isi (rapikan dulu kalau perlu)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Text('Simpan ke lomba:', style: Theme.of(context).textTheme.titleSmall),
          Live<Rows>(
            stream: shareTargetRepo.watchWritableCards,
            builder: (context, cards) {
              if (cards.isEmpty) {
                return const EmptyHint('Belum ada card lomba aktif. Buat card dulu di tab Tim.');
              }
              return Column(
                children: [
                  for (final c in cards)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        _cardId == c['id'] ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                      ),
                      title: Text(c['title'] as String),
                      subtitle: Text(c['team_name'] as String? ?? ''),
                      onTap: () => setState(() {
                        _cardId = c['id'] as String;
                        _teamId = c['team_id'] as String;
                      }),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
