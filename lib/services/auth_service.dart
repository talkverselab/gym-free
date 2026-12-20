import 'dart:io' show Platform;

import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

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

  // No account is built into the app. Until 2026-12-13 a development account
  // signed every install in by itself, and its credentials shipped inside the
  // APK and the source. Nobody is signed in unless they log in themselves;
  // never put credentials in the source.

  static bool _ready = false;
  static ApiUser? _user;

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
    await _store(r, email);
  }

  static Future<void> _store(Map r, String login) async {
    final token = r['token'] as String;
    final user = ApiUser(id: r['user_id'] as String, email: login);
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kToken, token);
    await sp.setString(_kUserId, user.id);
    await sp.setString(_kLogin, user.email);
    ApiClient.token = token;
    _user = user;
  }

  // ---- Apple / Google ----
  // The provider hands the app a signed ID token; the server checks it and
  // answers with our own bearer token. Nothing but the provider's stable
  // subject id is kept (no email, no name).

  /// Google OAuth client ids, given at build time with --dart-define.
  /// Empty = the Google button is not shown.
  static const googleIosClientId =
      String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');
  static const googleServerClientId =
      String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

  static bool get appleAvailable => Platform.isIOS;

  static bool get googleAvailable => Platform.isIOS
      ? googleIosClientId.isNotEmpty
      : googleServerClientId.isNotEmpty;

  /// What to call the signed-in account on screen.
  static String? get accountLabel {
    final login = currentUser?.email;
    if (login == null) return null;
    if (login.startsWith('apple:')) return 'Apple';
    if (login.startsWith('google:')) return 'Google';
    return idFor(login);
  }

  static bool get isSocial {
    final login = currentUser?.email ?? '';
    return login.startsWith('apple:') || login.startsWith('google:');
  }

  /// False when the person closed the Apple sheet.
  static Future<bool> signInWithApple() async {
    await init();
    final AuthorizationCredentialAppleID cred;
    try {
      cred = await SignInWithApple.getAppleIDCredential(scopes: const []);
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) return false;
      rethrow;
    }
    final token = cred.identityToken;
    if (token == null) throw const ApiException(0, 'no identity token');
    await _social('apple', token);
    return true;
  }

  static bool _googleReady = false;

  /// False when the person closed the Google sheet.
  static Future<bool> signInWithGoogle() async {
    await init();
    final g = GoogleSignIn.instance;
    if (!_googleReady) {
      await g.initialize(
        clientId: Platform.isIOS ? googleIosClientId : null,
        serverClientId:
            googleServerClientId.isEmpty ? null : googleServerClientId,
      );
      _googleReady = true;
    }
    final GoogleSignInAccount account;
    try {
      account = await g.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return false;
      rethrow;
    }
    final token = account.authentication.idToken;
    if (token == null) throw const ApiException(0, 'no identity token');
    await _social('google', token);
    return true;
  }

  static Future<void> _social(String provider, String idToken) async {
    final r = await ApiClient.call('POST', '/auth/$provider',
        body: {'id_token': idToken}, auth: false) as Map;
    await _store(r, r['login'] as String);
  }

  /// Deletes the account and everything stored for it on the server, then
  /// signs out here. Records on this device stay. Throws when offline —
  /// nothing is deleted then.
  static Future<void> deleteAccount() async {
    if (_user == null) return;
    await ApiClient.call('DELETE', '/me');
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kToken);
    await sp.remove(_kUserId);
    await sp.remove(_kLogin);
    ApiClient.token = null;
    _user = null;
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
