import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

/// Thin wrapper around Supabase email/password auth.
///
/// NOTE (deliberately deferred, not forgotten): the real product plan
/// calls for phone OTP as the primary identifier, since a phone number
/// is what masked-calling / anti-circumvention features hang off of
/// later. Email/password is used here purely to get a working demo
/// live before Tuesday without needing an SMS provider configured.
class AuthService {
  static User? get currentUser => supabase.auth.currentUser;

  static bool get isLoggedIn => currentUser != null;

  static Stream<AuthState> get authStateChanges =>
      supabase.auth.onAuthStateChange;

  static Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) {
    return supabase.auth.signUp(email: email, password: password);
  }

  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return supabase.auth.signInWithPassword(email: email, password: password);
  }

  static Future<void> signOut() {
    return supabase.auth.signOut();
  }
}
