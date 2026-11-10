import 'dart:convert';
import 'dart:io';

/// Thin JSON client for the Gym Free API Worker (`cloudflare/src/index.js`,
/// D1 `gymfree-db`). Replaced the Supabase client on 2026-10-26.
class ApiClient {
  ApiClient._();

  static const base = 'https://gymfree-api.talkverse-lab.workers.dev';

  /// Bearer token of the signed-in user, set by [AuthService].
  static String? token;

  /// Sends one request ([bytes] + [contentType] for a file, else [body] as
  /// JSON). Returns the decoded JSON body on 2xx and throws
  /// [ApiException] otherwise (including no network).
  static Future<dynamic> call(String method, String path,
      {Object? body, List<int>? bytes, String? contentType, bool auth = true}) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      final req = await client
          .openUrl(method, Uri.parse('$base$path'))
          .timeout(const Duration(seconds: 20));
      req.headers.contentType =
          contentType == null ? ContentType.json : ContentType.parse(contentType);
      if (auth && token != null) {
        req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      if (bytes != null) {
        // a file (trainer photo): sent as is, not as JSON
        req.contentLength = bytes.length;
        req.add(bytes);
      } else if (body != null) {
        req.add(utf8.encode(jsonEncode(body)));
      }
      final res = await req.close().timeout(const Duration(seconds: 30));
      final text = await res.transform(utf8.decoder).join();
      final decoded = text.isEmpty ? null : jsonDecode(text);
      if (res.statusCode < 200 || res.statusCode >= 300) {
        final msg = decoded is Map && decoded['error'] is String
            ? decoded['error'] as String
            : 'HTTP ${res.statusCode}';
        throw ApiException(res.statusCode, msg);
      }
      return decoded;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(0, '$e');
    } finally {
      client.close(force: true);
    }
  }
}

class ApiException implements Exception {
  /// HTTP status; 0 when the request never got an answer.
  final int status;
  final String message;
  const ApiException(this.status, this.message);

  @override
  String toString() => message;
}
