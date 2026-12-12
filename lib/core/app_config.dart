import 'package:supabase_flutter/supabase_flutter.dart';

/// Runtime configuration.
///
/// Supabase credentials come from build flags:
///   flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
/// Without them the app runs in offline mode: no login, and projects are
/// saved to and loaded from the device only.
class AppConfig {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isOffline => supabaseUrl.isEmpty || supabaseAnonKey.isEmpty;

  /// Folder name used for projects in offline mode.
  static const String offlineUserId = 'local';

  /// The folder that holds the current user's projects: the Supabase user id
  /// when online, or [offlineUserId] when offline.
  static String? get userId =>
      isOffline ? offlineUserId : Supabase.instance.client.auth.currentUser?.id;
}
