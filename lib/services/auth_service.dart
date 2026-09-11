import 'package:supabase_flutter/supabase_flutter.dart';

/// Optional Supabase sign-in.
///
/// Gym Free stays local-first: every workout record lives on the device and
/// the app works fully without an account. Signing in only attaches the
/// device to a Supabase identity so records can be synced later.
///
/// Project `gym-free` (Seoul, ap-northeast-2). The publishable key is meant to
/// ship inside clients — what protects the data is row-level security on the
/// tables, not the secrecy of this key.
class AuthService {
  AuthService._();

  static const url = 'https://fxblyawzjtchsdzujawp.supabase.co';
  static const publishableKey =
      'sb_publishable_LDSNhY9PXyqDMVBSBXCB7Q_Yb_lhC-C';

  /// Supabase Auth wants an email. Users type a plain ID like `admin`, which
  /// maps onto this reserved domain — `.invalid` can never be a real mailbox
  /// (RFC 2606), so no confirmation mail is ever sent to a stranger.
  static const idDomain = 'gymfree.invalid';

  static bool _ready = false;

  static Future<void> init() async {
    if (_ready) return;
    await Supabase.initialize(url: url, publishableKey: publishableKey);
    _ready = true;
  }

  static SupabaseClient get _client => Supabase.instance.client;

  /// `admin` -> `admin@gymfree.invalid`; a real email is left alone.
  static String emailFor(String id) {
    final trimmed = id.trim();
    return trimmed.contains('@') ? trimmed : '$trimmed@$idDomain';
  }

  /// The ID as the user typed it, recovered from the stored email.
  static String idFor(String email) => email.endsWith('@$idDomain')
      ? email.substring(0, email.length - idDomain.length - 1)
      : email;

  static User? get currentUser => _ready ? _client.auth.currentUser : null;

  static bool get signedIn => currentUser != null;

  static String? get currentId {
    final email = currentUser?.email;
    return email == null ? null : idFor(email);
  }

  static Future<void> signIn(String id, String password) async {
    await init();
    await _client.auth.signInWithPassword(
      email: emailFor(id),
      password: password,
    );
  }

  static Future<void> signOut() async {
    if (!_ready) return;
    await _client.auth.signOut();
  }
}
