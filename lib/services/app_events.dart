import 'package:flutter/foundation.dart';

/// Peristiwa dari luar layar (notifikasi diketuk, link undangan dibuka) yang
/// ditangani oleh HomeShell begitu pengguna sudah masuk.

/// Id lomba yang perlu dibuka (dari notifikasi pengingat atau push).
final pendingOpenCard = ValueNotifier<String?>(null);

/// Kode tim atau token undangan dari link `hihulomba://gabung?k=...`.
final pendingJoinCode = ValueNotifier<String?>(null);
