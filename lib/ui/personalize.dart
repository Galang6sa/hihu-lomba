import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/repositories.dart';
import '../services/app_icon.dart';
import '../services/image_tools.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';
import 'widgets.dart';

/// Foto profil (galeri, karakter trio, foto Google, inisial) dan ikon app.

// ---------------------------------------------------------------------------
// Foto profil
// ---------------------------------------------------------------------------

/// Karakter + warna latar yang kontras (maskot tidak di atas warnanya sendiri).
const _characters = [
  (Cast.semi, Tone.lime),
  (Cast.semi, Tone.lavender),
  (Cast.semi, Tone.coral),
  (Cast.heksa, Tone.blue),
  (Cast.heksa, Tone.lavender),
  (Cast.heksa, Tone.coral),
  (Cast.koko, Tone.lime),
  (Cast.koko, Tone.blue),
  (Cast.koko, Tone.lavender),
];

Future<void> changeAvatarFlow(BuildContext context, Map<String, dynamic> profile) =>
    showHihuSheet<void>(context, builder: (_) => _AvatarSheet(profile: profile));

class _AvatarSheet extends StatefulWidget {
  const _AvatarSheet({required this.profile});

  final Map<String, dynamic> profile;

  @override
  State<_AvatarSheet> createState() => _AvatarSheetState();
}

class _AvatarSheetState extends State<_AvatarSheet> {
  bool _busy = false;

  String? get _preset => widget.profile['avatar_preset'] as String?;
  String? get _google => widget.profile['avatar_url'] as String?;
  bool get _hasPhoto => (widget.profile['avatar_data'] as String? ?? '').isNotEmpty;

  Future<void> _save(String message, {String? photo, String? preset}) async {
    setState(() => _busy = true);
    final ok = await runAction(context, () => accountRepo.setAvatar(photo: photo, preset: preset));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      HapticFeedback.lightImpact();
      Navigator.pop(context);
      showMessage(context, message);
    }
  }

  Future<void> _fromGallery() async {
    final fs.XFile? file;
    try {
      file = await fs.openFile(acceptedTypeGroups: const [
        fs.XTypeGroup(label: 'Foto', extensions: ['jpg', 'jpeg', 'png', 'webp', 'heic'], mimeTypes: ['image/*']),
      ]);
    } catch (e) {
      if (mounted) showMessage(context, errorMessage(e));
      return;
    }
    if (file == null || !mounted) return;
    setState(() => _busy = true);
    final data = await makeAvatar(await file.readAsBytes());
    if (!mounted) return;
    setState(() => _busy = false);
    if (data == null) {
      showMessage(context, 'Foto tidak bisa dibaca. Coba JPG atau PNG lain.');
      return;
    }
    await _save('Foto profil diganti', photo: data);
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final name = widget.profile['display_name'] as String?;
    final google = _google != null && _google!.startsWith('http');
    return SheetBody(
      leading: Avatar(name, userId: widget.profile['id'] as String?, size: 96),
      title: 'Foto profil',
      message: 'Terlihat oleh rekan setim di tugas, anggota, dan recap.',
      children: [
        Row(children: [
          Expanded(
            child: PillButton(
              label: 'Dari galeri',
              icon: Icons.photo_library_rounded,
              kind: PillKind.accent,
              expand: true,
              busy: _busy,
              onPressed: _busy ? null : _fromGallery,
            ),
          ),
          if (google) ...[
            const SizedBox(width: 10),
            Expanded(
              child: PillButton(
                label: 'Foto Google',
                icon: Icons.account_circle_rounded,
                kind: PillKind.soft,
                expand: true,
                onPressed: _busy || (_preset == null && !_hasPhoto)
                    ? null
                    : () => _save('Memakai foto akun Google'),
              ),
            ),
          ],
        ]),
        const SizedBox(height: 22),
        Text('Atau pilih karakter', style: context.tt.titleSmall),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            for (final (cast, tone) in _characters)
              Builder(builder: (context) {
                final key = '${cast.name}:${tone.name}';
                final selected = !_hasPhoto && _preset == key;
                return Pressable(
                  onTap: _busy ? null : () => _save('Foto profil diganti', preset: key),
                  semanticLabel: 'Karakter ${cast.name} latar ${tone.name}',
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: selected ? hc.ink : Colors.transparent, width: 3),
                    ),
                    child: LayoutBuilder(
                      builder: (context, box) => ClipOval(child: AvatarCharacter(cast: cast, tone: tone, size: box.maxWidth)),
                    ),
                  ),
                );
              }),
          ],
        ),
        const SizedBox(height: 16),
        Center(
          child: TextButton.icon(
            onPressed: _busy || (!_hasPhoto && _preset == 'inisial:nama')
                ? null
                : () => _save('Memakai inisial nama', preset: 'inisial:nama'),
            icon: const Icon(Icons.text_fields_rounded),
            label: const Text('Pakai inisial nama saja'),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Ikon app
// ---------------------------------------------------------------------------

Future<void> changeAppIconFlow(BuildContext context) async {
  if (!canChangeAppIcon) {
    showMessage(context, 'Ganti ikon hanya tersedia di Android.');
    return;
  }
  final current = await currentAppIcon();
  if (!context.mounted) return;
  if (current == null) {
    showMessage(context, 'Ganti ikon butuh versi app terbaru. Perbarui dulu, lalu coba lagi.');
    return;
  }
  final picked = await showHihuSheet<String>(context, builder: (_) => _IconSheet(current: current));
  if (picked == null || picked == current || !context.mounted) return;
  final ok = await runAction(context, () => setAppIcon(picked));
  if (ok && context.mounted) {
    HapticFeedback.mediumImpact();
    showMessage(context, 'Ikon diganti ke ${appIconNames[picked]}. Layar utama memperbaruinya dalam beberapa detik.');
  }
}

class _IconSheet extends StatelessWidget {
  const _IconSheet({required this.current});

  final String current;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return SheetBody(
      title: 'Ikon app',
      message: 'Pilih wajah Hihu di layar utama HP-mu. Di sebagian HP, app tertutup sekali saat ikon berganti; '
          'buka lagi dari ikon yang baru.',
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.86,
          children: [
            for (final key in appIconKeys)
              Pressable(
                onTap: () => Navigator.pop(context, key),
                semanticLabel: 'Ikon ${appIconNames[key]}',
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: key == current ? hc.tone(Tone.lime).soft : hc.card,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: key == current ? hc.ink : hc.line, width: key == current ? 2.5 : 1),
                  ),
                  child: Column(children: [
                    Expanded(child: Image.asset('assets/ikon/$key.png', filterQuality: FilterQuality.medium)),
                    const SizedBox(height: 8),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      if (key == current) ...[
                        Icon(Icons.check_circle_rounded, size: 18, color: hc.ink),
                        const SizedBox(width: 4),
                      ],
                      Text(appIconNames[key]!, style: context.tt.titleSmall),
                    ]),
                  ]),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
