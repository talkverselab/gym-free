import 'dart:io';

import '../data/storage.dart';
import 'api_client.dart';
import 'auth_service.dart';

/// Sends the joint-coordinate recordings (`.gfpose`) on this phone to the
/// user's account on the server — only when the user taps the tile in Profile.
///
/// Why: the recordings never leave the phone otherwise, and the counting
/// algorithms can only be measured against real workouts. The files hold what
/// they always held (33 joints per frame, no video, no face).
class PoseUpload {
  PoseUpload._();

  /// Uploads every recording the server does not have yet. [onProgress] gets
  /// (done, total). Returns (sent, total on phone), or null when signed out or
  /// the server could not be reached at all.
  static Future<(int, int)?> sendAll(
      {void Function(int done, int total)? onProgress}) async {
    if (!AuthService.signedIn) return null;
    final Set<String> have;
    try {
      final res = await ApiClient.call('GET', '/me/poses');
      have = {for (final n in (res['names'] as List? ?? const [])) '$n'};
    } catch (_) {
      return null;
    }
    final dir = await Storage.posesDir();
    final files = [
      await for (final f in dir.list())
        if (f is File && f.path.endsWith('.gfpose')) f
    ];
    final todo = [
      for (final f in files)
        if (!have.contains(f.uri.pathSegments.last)) f
    ];
    var sent = 0;
    for (var i = 0; i < todo.length; i++) {
      final name = todo[i].uri.pathSegments.last;
      try {
        await ApiClient.call('PUT', '/me/poses/${Uri.encodeComponent(name)}',
            bytes: await todo[i].readAsBytes(),
            contentType: 'application/octet-stream');
        sent++;
      } catch (_) {
        // one bad file must not stop the rest; the next tap retries it
      }
      onProgress?.call(i + 1, todo.length);
    }
    return (sent, files.length);
  }
}
