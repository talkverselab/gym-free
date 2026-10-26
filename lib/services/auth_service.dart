import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';

/// Optional sign-in.
///
/// Gym Free stays local-first: every workout record lives on the device and
/// the app works fully without an account. Signing in only attaches the
/// device to an account so records can be synced.
///
/// Backend: the Gym Free API Worker (`cloudflare/`, D1 `gymfree-db`) since
/// 2026-10-26 — it replaced the Supabase project `gym-free`. The Worker checks
/// the password and hands back a bearer token, kept in shared preferences so
/// the app stays signed in across launches.
class AuthService {
  AuthService._();

  static const _kToken = 'auth.token';
  static const _kUserId = 'auth.userId';
  static const _kLogin = 'auth.login';

  /// Accounts are keyed by an email (carried over from Supabase Auth). Users
  /// type a plain ID like `admin`, which
  /// maps onto this reserved domain — `.invalid` can never be a real mailbox
  /// (RFC 2606), so no confirmation mail is ever sent to a stranger.
  static const idDomain = 'gymfree.invalid';

  // ---------------------------------------------------------------------
  // Development sign-in
  //
  // While the app is being built it is always signed in as one account, so
  // everything recorded on the phone lands on the server and comes back after a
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
  static ApiUser? _user;

  /// Set when [devAutoLogin] is on but signing in did not work — the profile
  /// screen shows why instead of silently looking signed out.
  static String? devLoginError;

  static Future<void> init() async {
    if (_ready) return;
    final sp = await SharedPreferences.getInstance();
    final token = sp.getString(_kToken);
    final id = sp.getString(_kUserId);
    final login = sp.getString(_kLogin);
    if (token != null && id != null && login != null) {
      ApiClient.token = token;
      _user = ApiUser(id: id, email: login);
    }
    _ready = true;
  }

  /// Signs in as the development account when nobody is signed in already.
  /// Never throws: no network, no app.
  static Future<void> signInAsDeveloper() async {
    if (!devAutoLogin || signedIn) return;
    try {
      await _signIn(_devEmail, _devPassword);
      devLoginError = null;
    } on ApiException catch (e) {
      devLoginError = e.message;
    } catch (e) {
      devLoginError = '$e';
    }
  }

  /// `admin` -> `admin@gymfree.invalid`; a real email is left alone.
  static String emailFor(String id) {
    final trimmed = id.trim();
    return trimmed.contains('@') ? trimmed : '$trimmed@$idDomain';
  }

  /// The ID as the user typed it, recovered from the stored email.
  static String idFor(String email) => email.endsWith('@$idDomain')
      ? email.substring(0, email.length - idDomain.length - 1)
      : email;

  static ApiUser? get currentUser => _user;

  static bool get signedIn => currentUser != null;

  static String? get currentId {
    final email = currentUser?.email;
    return email == null ? null : idFor(email);
  }

  static Future<void> signIn(String id, String password) async {
    await init();
    await _signIn(emailFor(id), password);
  }

  /// Throws [ApiException] — status 401 for a wrong ID or password.
  static Future<void> _signIn(String email, String password) async {
    final r = await ApiClient.call('POST', '/auth/login',
        body: {'login': email, 'password': password}, auth: false) as Map;
    final token = r['token'] as String;
    final user = ApiUser(id: r['user_id'] as String, email: email);
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kToken, token);
    await sp.setString(_kUserId, user.id);
    await sp.setString(_kLogin, user.email);
    ApiClient.token = token;
    _user = user;
  }

  static Future<void> signOut() async {
    if (_user == null) return;
    try {
      await ApiClient.call('POST', '/me/logout');
    } catch (_) {
      // offline: the token is forgotten locally either way
    }
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kToken);
    await sp.remove(_kUserId);
    await sp.remove(_kLogin);
    ApiClient.token = null;
    _user = null;
  }
}

class ApiUser {
  final String id;
  final String email;
  const ApiUser({required this.id, required this.email});
}
