/// Konfigurasi dibaca saat build lewat:
///   flutter run --dart-define-from-file=config.json
/// Salin config.example.json menjadi config.json lalu isi nilainya.
/// config.json tidak boleh di-commit (sudah ada di .gitignore).
class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Publishable key (dulu disebut anon key) dari Supabase > Project Settings > API Keys.
  static const supabaseKey = String.fromEnvironment('SUPABASE_KEY');

  /// URL instance PowerSync, mis. https://xxxx.powersync.journeyapps.com
  static const powersyncUrl = String.fromEnvironment('POWERSYNC_URL');

  /// Client ID OAuth Google bertipe "Web application" (bukan yang Android).
  static const googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

  static List<String> missingKeys() => [
        if (supabaseUrl.isEmpty) 'SUPABASE_URL',
        if (supabaseKey.isEmpty) 'SUPABASE_KEY',
        if (powersyncUrl.isEmpty) 'POWERSYNC_URL',
        if (googleWebClientId.isEmpty) 'GOOGLE_WEB_CLIENT_ID',
      ];
}
