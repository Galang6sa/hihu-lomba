import 'dart:async';

import 'package:flutter/material.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/text_clean.dart';
import 'card_screen.dart';
import 'kit.dart';
import 'mascot.dart';
import 'parts.dart';
import 'theme.dart';
import 'visuals.dart';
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
      MaterialPageRoute<void>(builder: (_) => ShareToCardScreen(text: texts.join('\n\n'))),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// "Simpan dari WA": rapikan teks, pilih jenis, pilih card. Card yang di-pin
/// ada di atas, jadi pilihan paling mungkin paling dekat (Hick's Law).
class ShareToCardScreen extends StatefulWidget {
  const ShareToCardScreen({super.key, required this.text});

  final String text;

  @override
  State<ShareToCardScreen> createState() => _ShareToCardScreenState();
}

class _ShareToCardScreenState extends State<ShareToCardScreen> {
  late final bool _hasStamps = hasWhatsAppStamps(widget.text);
  late bool _clean = _hasStamps;
  late final _body = TextEditingController(text: _hasStamps ? cleanWhatsApp(widget.text) : widget.text);
  String _kind = 'catatan';
  String? _cardId;
  String? _teamId;
  String? _cardTitle;
  bool _busy = false;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  void _toggleClean() {
    setState(() {
      _clean = !_clean;
      _body.text = _clean ? cleanWhatsApp(widget.text) : widget.text;
    });
  }

  Future<void> _save() async {
    final cardId = _cardId;
    final teamId = _teamId;
    if (cardId == null || teamId == null || _body.text.trim().isEmpty) return;
    setState(() => _busy = true);
    final ok = await runAction(
      context,
      () => noteRepo.addNote(cardId: cardId, teamId: teamId, kind: _kind, body: _body.text),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      // Navigator & messenger diambil sebelum layar ini ditutup, supaya tombol
      // "Buka" tetap bekerja setelah context layar ini tidak aktif.
      final navigator = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text('Tersimpan di ${_cardTitle ?? 'card'}'),
          action: SnackBarAction(
            label: 'Buka',
            onPressed: () => navigator.push(MaterialPageRoute<void>(builder: (_) => CardScreen(cardId: cardId))),
          ),
        ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 20),
              children: [
                Row(children: [
                  CircleIconButton(
                    icon: Icons.close_rounded,
                    tooltip: 'Batal',
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ]),
                const SizedBox(height: 14),
                Text('Simpan dari WA', style: context.tt.displaySmall),
                const SizedBox(height: 4),
                Text('Supaya hasil diskusi tidak tenggelam di grup.', style: context.tt.bodyMedium?.copyWith(color: hc.ink3)),
                const SizedBox(height: 16),
                TextField(
                  controller: _body,
                  minLines: 3,
                  maxLines: 8,
                  textCapitalization: TextCapitalization.sentences,
                  style: context.tt.bodyLarge,
                  decoration: fieldDecoration(context, hint: 'Isi catatan'),
                ),
                if (_hasStamps) ...[
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ChoicePill(
                      label: 'Hapus jam & tanggal WA',
                      icon: Icons.auto_awesome_rounded,
                      selected: _clean,
                      onTap: _toggleClean,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Row(children: [
                  for (final kind in const ['catatan', 'keputusan']) ...[
                    if (kind == 'keputusan') const SizedBox(width: 10),
                    Expanded(
                      child: _KindTile(
                        kind: kind,
                        selected: _kind == kind,
                        onTap: () => setState(() => _kind = kind),
                      ),
                    ),
                  ],
                ]),
                const SectionTitle('Simpan ke lomba'),
                Live<Rows>(
                  stream: shareTargetRepo.watchWritableCards,
                  builder: (context, cards) {
                    if (cards.isEmpty) {
                      return const EmptyState(
                        compact: true,
                        pose: Pose.mikir,
                        who: Cast.heksa,
                        title: 'Belum ada card aktif',
                        message: 'Buat card lomba dulu dari tombol + di beranda.',
                      );
                    }
                    return Column(children: [
                      for (final c in cards)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _TargetTile(
                            card: c,
                            selected: _cardId == c['id'],
                            onTap: () => setState(() {
                              _cardId = c['id'] as String;
                              _teamId = c['team_id'] as String;
                              _cardTitle = c['title'] as String?;
                            }),
                          ),
                        ),
                    ]);
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(hPage, 8, hPage, 12),
            child: PillButton(
              label: _cardTitle == null ? 'Pilih lomba dulu' : 'Simpan ke ${_cardTitle!}',
              icon: Icons.check_rounded,
              kind: PillKind.accent,
              large: true,
              expand: true,
              busy: _busy,
              onPressed: _cardId == null ? null : _save,
            ),
          ),
        ]),
      ),
    );
  }
}

class _KindTile extends StatelessWidget {
  const _KindTile({required this.kind, required this.selected, required this.onTap});

  final String kind;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final v = noteVisual(kind);
    return Pressable(
      onTap: onTap,
      haptic: true,
      semanticLabel: noteKindLabels[kind],
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: hc.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? hc.ink : hc.line, width: selected ? 2 : 1),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconTile(v.icon, tone: v.tone, size: 38, strong: selected),
          const SizedBox(height: 10),
          Text(noteKindLabels[kind] ?? kind, style: context.tt.titleSmall),
          Text(
            kind == 'keputusan' ? 'Yang sudah disepakati' : 'Info, hasil rapat',
            style: context.tt.bodySmall?.copyWith(color: hc.ink3),
          ),
        ]),
      ),
    );
  }
}

class _TargetTile extends StatelessWidget {
  const _TargetTile({required this.card, required this.selected, required this.onTap});

  final Map<String, dynamic> card;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final v = kindVisual(card['kind'] as String?);
    return Pressable(
      onTap: onTap,
      haptic: true,
      semanticLabel: card['title'] as String?,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: hc.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? hc.ink : Colors.transparent, width: 2),
        ),
        child: Row(children: [
          IconTile(v.icon, tone: v.tone, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(card['title'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
              Text(card['team_name'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
            ]),
          ),
          if (asInt(card['pinned']) == 1) ...[
            Icon(Icons.push_pin_rounded, size: 16, color: hc.ink3),
            const SizedBox(width: 8),
          ],
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: selected ? Brand.lime : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: selected ? Brand.lime : hc.ink3, width: 2),
            ),
            child: selected ? const Icon(Icons.check_rounded, size: 16, color: Brand.ink) : null,
          ),
        ]),
      ),
    );
  }
}
