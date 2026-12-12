import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'kit.dart';
import 'theme.dart';

/// Mode pilih: tahan lama satu item untuk mulai memilih, ketuk item lain untuk
/// menambah atau melepas, lalu jalankan satu aksi untuk semuanya. Tombol
/// kembali atau X membatalkan pilihan.
class SelectionController<T> extends ChangeNotifier {
  final Map<String, T> _items = {};
  bool _picking = false;

  /// Mode pilih aktif: ada item terpilih, atau tombol "Pilih" ditekan.
  bool get active => _items.isNotEmpty || _picking;

  /// Masuk mode pilih tanpa tahan lama (tombol "Pilih" yang kelihatan).
  void beginPicking() {
    _picking = true;
    HapticFeedback.selectionClick();
    notifyListeners();
  }
  int get count => _items.length;
  List<T> get items => List.unmodifiable(_items.values);
  bool contains(String id) => _items.containsKey(id);

  void toggle(String id, T item) {
    if (_items.remove(id) == null) _items[id] = item;
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void start(String id, T item) {
    _items[id] = item;
    HapticFeedback.mediumImpact();
    notifyListeners();
  }

  void selectAll(Map<String, T> all) {
    _items
      ..clear()
      ..addAll(all);
    notifyListeners();
  }

  void clear() {
    if (_items.isEmpty && !_picking) return;
    _items.clear();
    _picking = false;
    notifyListeners();
  }

  /// Membuang pilihan yang sudah tidak ada di daftar (mis. terhapus dari HP
  /// lain) dan memperbarui datanya. Dipanggil dari build, jadi diundur.
  void sync(Map<String, T> current) {
    if (_items.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      var changed = false;
      for (final id in _items.keys.toList()) {
        final fresh = current[id];
        if (fresh == null) {
          _items.remove(id);
          changed = true;
        } else {
          _items[id] = fresh;
        }
      }
      if (changed) notifyListeners();
    });
  }
}

/// Satu aksi untuk item terpilih.
class BulkAction<T> {
  const BulkAction({
    required this.label,
    required this.icon,
    required this.run,
    this.tone = Tone.neutral,
    this.danger = false,
    this.single = false,
    this.when,
  });

  final String label;
  final IconData icon;
  final Tone tone;
  final bool danger;

  /// Hanya muncul kalau tepat satu item dipilih (mis. Ganti nama).
  final bool single;

  /// Syarat tambahan, mis. hanya ketua.
  final bool Function(List<T> items)? when;

  /// Konfirmasi (jika perlu) dilakukan di dalam [run]. Kembalikan false
  /// supaya pilihan tidak dibatalkan setelahnya.
  final Future<bool> Function(BuildContext context, List<T> items) run;

  bool available(List<T> items) => (!single || items.length == 1) && (when?.call(items) ?? true);
}

/// Membungkus layar: bar aksi melayang muncul di atas saat ada pilihan.
class SelectionScope<T> extends StatelessWidget {
  const SelectionScope({
    super.key,
    required this.controller,
    required this.actions,
    required this.child,
    required this.noun,
    this.all,
  });

  final SelectionController<T> controller;
  final List<BulkAction<T>> actions;
  final Widget child;

  /// "lomba", "tugas", "berkas", ...
  final String noun;

  /// Semua item yang bisa dipilih di layar ini (untuk "Pilih semua").
  final Map<String, T> Function()? all;

  @override
  Widget build(BuildContext context) {
    // Tab yang sedang tidak tampil (IndexedStack) melepas pilihannya, supaya
    // tombol kembali di tab lain tidak tertahan.
    final shown = TickerMode.valuesOf(context).enabled;
    if (!shown && controller.active) WidgetsBinding.instance.addPostFrameCallback((_) => controller.clear());
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => PopScope(
        canPop: !shown || !controller.active,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) controller.clear();
        },
        child: Stack(fit: StackFit.passthrough, children: [
          child,
          Positioned(
            left: 10,
            right: 10,
            top: 0,
            child: SafeArea(
              bottom: false,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutBack,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, -0.6), end: Offset.zero).animate(anim),
                    child: child,
                  ),
                ),
                child: controller.active
                    ? _SelectionBar<T>(
                        key: const ValueKey('bar'),
                        controller: controller,
                        actions: actions,
                        noun: noun,
                        all: all,
                      )
                    : const SizedBox.shrink(key: ValueKey('none')),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _SelectionBar<T> extends StatelessWidget {
  const _SelectionBar({super.key, required this.controller, required this.actions, required this.noun, this.all});

  final SelectionController<T> controller;
  final List<BulkAction<T>> actions;
  final String noun;
  final Map<String, T> Function()? all;

  Future<void> _run(BuildContext context, BulkAction<T> action) async {
    final items = controller.items;
    final clear = await action.run(context, items);
    if (clear) controller.clear();
  }

  Future<void> _more(BuildContext context, List<BulkAction<T>> available) async {
    final everything = all?.call();
    final choice = await showOptionsSheet<int>(
      context,
      title: '${controller.count} $noun dipilih',
      options: [
        if (everything != null && everything.length > controller.count)
          SheetOption(-1, 'Pilih semua (${everything.length})', Icons.select_all_rounded),
        for (var i = 0; i < available.length; i++)
          SheetOption(i, available[i].label, available[i].icon, tone: available[i].tone, danger: available[i].danger),
      ],
    );
    if (choice == null || !context.mounted) return;
    if (choice == -1) {
      controller.selectAll(everything!);
    } else {
      await _run(context, available[choice]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final items = controller.items;
    final available = items.isEmpty ? <BulkAction<T>>[] : actions.where((a) => a.available(items)).toList();
    // Tiga aksi pertama tampil sebagai tombol; semuanya (berlabel) ada di "Lainnya".
    final quick = available.take(3).toList();
    return Material(
      color: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.fromLTRB(4, 4, 6, 4),
        decoration: BoxDecoration(
          color: hc.anchor,
          borderRadius: BorderRadius.circular(99),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.22), blurRadius: 24, offset: const Offset(0, 10))],
        ),
        child: Row(children: [
          IconButton(
            tooltip: 'Batal memilih',
            onPressed: controller.clear,
            icon: Icon(Icons.close_rounded, color: hc.onAnchor),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 160),
              transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
              child: Text(
                controller.count == 0 ? 'Ketuk $noun untuk memilih' : '${controller.count} $noun',
                key: ValueKey(controller.count),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.tt.titleSmall?.copyWith(color: hc.onAnchor),
              ),
            ),
          ),
          for (final a in quick)
            IconButton(
              tooltip: a.label,
              onPressed: () => _run(context, a),
              icon: Icon(a.icon, color: a.danger ? hc.tone(Tone.coral).strong : (a.tone == Tone.neutral ? hc.onAnchor : Brand.lime)),
            ),
          const SizedBox(width: 2),
          Pressable(
            onTap: () => _more(context, available),
            semanticLabel: 'Semua aksi',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: Brand.lime, borderRadius: BorderRadius.circular(99)),
              child: Text('Aksi', style: context.tt.labelLarge?.copyWith(color: Brand.ink)),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Item yang bisa dipilih: tahan lama untuk mulai, ketuk untuk menambah atau
/// melepas selama mode pilih aktif. Di luar mode pilih, ketukan diteruskan ke
/// [child] seperti biasa.
class BulkItem<T> extends StatelessWidget {
  const BulkItem({
    super.key,
    required this.controller,
    required this.id,
    required this.item,
    required this.child,
    this.radius = 24,
    this.enabled = true,
    this.row = false,
  });

  final SelectionController<T> controller;
  final String id;
  final T item;
  final Widget child;
  final double radius;
  final bool enabled;

  /// Baris dalam daftar: latar diberi warna dan tanda centang di kanan;
  /// selain itu (kartu): bingkai dan centang di pojok kanan atas.
  final bool row;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final hc = context.hc;
        final active = controller.active;
        final selected = controller.contains(id);
        final badge = AnimatedScale(
          scale: selected ? 1 : (active ? 0.85 : 0),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutBack,
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: selected ? hc.tone(Tone.blue).strong : hc.card,
              shape: BoxShape.circle,
              border: Border.all(color: selected ? hc.card : hc.ink3, width: 2),
            ),
            child: selected ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
          ),
        );
        return Semantics(
          selected: selected,
          onLongPressHint: active ? null : 'pilih',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onLongPress: () {
              if (active) {
                controller.toggle(id, item);
              } else {
                controller.start(id, item);
              }
            },
            onTap: active ? () => controller.toggle(id, item) : null,
            child: Stack(children: [
              AbsorbPointer(
                absorbing: active,
                child: AnimatedScale(
                  scale: selected && !row ? 0.96 : 1,
                  duration: const Duration(milliseconds: 160),
                  child: child,
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    decoration: BoxDecoration(
                      color: selected && row ? hc.tone(Tone.blue).soft.withValues(alpha: 0.55) : Colors.transparent,
                      borderRadius: BorderRadius.circular(radius),
                      border: selected && !row ? Border.all(color: hc.tone(Tone.blue).strong, width: 3) : null,
                    ),
                  ),
                ),
              ),
              if (row)
                Positioned(top: 0, bottom: 0, right: 4, child: IgnorePointer(child: Center(child: badge)))
              else
                Positioned(top: 10, right: 10, child: IgnorePointer(child: badge)),
            ]),
          ),
        );
      },
    );
  }
}


/// Tombol "Pilih" yang kelihatan, supaya mode pilih tidak hanya bisa dibuka
/// lewat tahan lama.
class PickButton<T> extends StatelessWidget {
  const PickButton({super.key, required this.controller});

  final SelectionController<T> controller;

  @override
  Widget build(BuildContext context) {
    return CircleIconButton(
      icon: Icons.checklist_rounded,
      tooltip: 'Pilih beberapa',
      onPressed: controller.beginPicking,
    );
  }
}
