import 'package:supabase_flutter/supabase_flutter.dart';

/// Fill these in from your Supabase project's Settings -> API page,
/// or better: pass them at build/run time with --dart-define so the
/// real keys never get committed to source control:
///
///   flutter run \
///     --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///     --dart-define=SUPABASE_ANON_KEY=your-anon-key
///
/// The hardcoded fallbacks below are placeholders — the app will not
/// work until you replace them or pass the dart-define values.
class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://YOUR-PROJECT-REF.supabase.co',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'YOUR-ANON-KEY',
  );

  static Future<void> init() async {
    await Supabase.initialize(url: url, anonKey: anonKey);
  }
}

/// Shorthand accessor used throughout the app.
SupabaseClient get supabase => Supabase.instance.client;
