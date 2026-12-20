/// Compile-time backend config. Values come from `--dart-define` only.
/// Never put the service role key in the app.
abstract final class BackendConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Live sync is enabled only when both values are present and the URL is HTTPS.
  static bool get isConfigured {
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      return false;
    }
    final uri = Uri.tryParse(supabaseUrl);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
  }
}
