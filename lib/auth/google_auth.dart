import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../app_config.dart';

bool _initialized = false;

/// Login Google native di Android (Credential Manager), lalu menukar ID token
/// Google menjadi sesi Supabase.
///
/// Syarat di Google Cloud (lihat README):
///  * OAuth client "Web application"  -> GOOGLE_WEB_CLIENT_ID (dipakai di sini)
///  * OAuth client "Android" dengan SHA-1 debug DAN rilis
///  * Kedua client ID didaftarkan di Supabase > Authentication > Providers > Google
Future<void> signInWithGoogle() async {
  final google = GoogleSignIn.instance;
  if (!_initialized) {
    await google.initialize(serverClientId: AppConfig.googleWebClientId);
    _initialized = true;
  }

  final account = await google.authenticate();
  final idToken = account.authentication.idToken;
  if (idToken == null) {
    throw StateError('Google tidak mengirim ID token. Periksa GOOGLE_WEB_CLIENT_ID.');
  }

  await Supabase.instance.client.auth.signInWithIdToken(
    provider: OAuthProvider.google,
    idToken: idToken,
  );
}
