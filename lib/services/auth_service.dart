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

  // ---------------------------------------------------------------------
  // Development sign-in
  //
  // While the app is being built it is always signed in as one account, so
  // everything recorded on the phone lands in Supabase and comes back after a
  // reinstall without anyone having to log in.
  //
  // These credentials ship inside the APK, and that APK is downloadable from
  // the public releases repo — so anyone could read them and sign in as this
  // account. That is acceptable for a throwaway dev account holding only
  // workout logs. Set [devAutoLogin] to false (and change the password)
  // before the app goes to anyone else.
  // ---------------------------------------------------------------------
  static const devAutoLogin = true;
  static const _devEmail = 'jhaha84@gmail.com';
  static const _devPassword = '000000';

  static bool _ready = false;

  /// Set when [devAutoLogin] is on but signing in did not work — the profile
  /// screen shows why instead of silently looking signed out.
  static String? devLoginError;

  static Future<void> init() async {
    if (_ready) return;
    await Supabase.initialize(url: url, publishableKey: publishableKey);
    _ready = true;
  }

  /// Signs in as the development account when nobody is signed in already.
  /// Never throws: no network, no app.
  static Future<void> signInAsDeveloper() async {
    if (!devAutoLogin || signedIn) return;
    try {
      await _client.auth.signInWithPassword(
        email: _devEmail,
        password: _devPassword,
      );
      devLoginError = null;
    } on AuthException catch (e) {
      devLoginError = e.message;
    } catch (e) {
      devLoginError = '$e';
    }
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
