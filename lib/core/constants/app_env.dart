class AppEnv {
  const AppEnv._();

  static const String _rawSupabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://cqwrmlhuncliuzpkuimd.supabase.co',
  );

  static const String _rawPublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_GYN6fHifszfXtr9epDBP_w_2b_3sN8X',
  );

  static String get supabaseUrl => _rawSupabaseUrl.trim();

  static String get supabasePublishableKey => _rawPublishableKey.trim();

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;

  static bool get isDemoMode => !isSupabaseConfigured;
}