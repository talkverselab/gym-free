import 'dart:io';

import '../models/trainer.dart';
import 'api_client.dart';
import 'auth_service.dart';

/// Server access for the trainer platform — intro pages, trainer sign-up,
/// reviews. Backend: the Gym Free API Worker (`cloudflare/src/trainers.js`,
/// D1 tables `schema_0003_trainers.sql`, photos in R2 `gymfree-files`).
///
/// Nothing here throws. A read answers [Fetched] (`ok` false = signed out, no
/// network, or the server refused) and a write answers true/false, so every
/// trainer screen can show a plain state instead of crashing.
///
/// What the server decides, not the app: status / tier / commission, cert
/// `verified`, who appears in the list, and that the trainer's own account
/// never receives review text.
class TrainerService {
  TrainerService._();

  /// Photo folder name, one sub-folder per trainer.
  static const bucket = 'trainer-photos';

  static bool get signedIn => AuthService.signedIn;

  static Map<String, dynamic> _map(Object? v) =>
      v is Map ? Map<String, dynamic>.from(v) : const {};

  static List<Map<String, dynamic>> _list(Object? v) =>
      [for (final e in (v as List? ?? const [])) _map(e)];

  static Future<Fetched<T>> _read<T>(
      String path, T Function(Map<String, dynamic> j) parse) async {
    if (!signedIn) return Fetched<T>.failed();
    try {
      return Fetched.ok(parse(_map(await ApiClient.call('GET', path))));
    } catch (_) {
      return Fetched<T>.failed();
    }
  }

  static Future<bool> _write(String method, String path, [Object? body]) async {
    if (!signedIn) return false;
    try {
      await ApiClient.call(method, path, body: body);
      return true;
    } catch (_) {
      return false;
    }
  }

  // ------------------------------------------------------------ my profile

  /// The signed-in user's trainer row, or `ok` with null when they have not
  /// registered yet.
  static Future<Fetched<Trainer?>> myProfile() => _read('/me/trainer',
      (j) => j['trainer'] == null ? null : Trainer.fromJson(_map(j['trainer'])));

  /// Registers (first save, starts `pending`) or updates the profile.
  static Future<bool> saveMyProfile({
    required String displayName,
    required String bio,
    required List<String> specialties,
    required List<TrainerCert> certs,
  }) =>
      _write('PUT', '/me/trainer', {
        'display_name': displayName,
        'bio': bio,
        'specialties': specialties,
        'certs': [for (final c in certs) c.toJson()],
      });

  // ---------------------------------------------------------------- photos

  /// Only ever asked for the signed-in trainer's own photos; a customer gets
  /// photo URLs inside [detail].
  static Future<Fetched<List<TrainerPhoto>>> photos(String trainerId) => _read(
      '/me/trainer/photos',
      (j) => [for (final p in _list(j['photos'])) TrainerPhoto.fromJson(p)]);

  static Future<TrainerPhoto?> addPhoto(File file, {int position = 0}) async {
    if (!signedIn) return null;
    try {
      final bytes = await file.readAsBytes();
      final res = await ApiClient.call(
          'POST', '/me/trainer/photos?position=$position',
          bytes: bytes, contentType: 'application/octet-stream');
      return TrainerPhoto.fromJson(_map(res));
    } catch (_) {
      return null;
    }
  }

  static Future<bool> deletePhoto(TrainerPhoto photo) =>
      _write('DELETE', '/me/trainer/photos/${photo.id}');

  /// `trainer-photos/<uid>/x.jpg` and `<uid>/x.jpg` name the same object.
  static String objectPathOf(String storagePath) =>
      storagePath.startsWith('$bucket/')
          ? storagePath.substring(bucket.length + 1)
          : storagePath;

  /// Browser-loadable URL for a stored path (photos are public, like a shop
  /// window). Null for an empty path.
  static String? publicUrl(String? storagePath) =>
      storagePath == null || storagePath.isEmpty
          ? null
          : '${ApiClient.base}/$bucket/${objectPathOf(storagePath)}';

  // ----------------------------------------------------------------- plans

  /// The signed-in trainer's own price list (inactive plans included).
  static Future<Fetched<List<TrainerPlan>>> plans(String trainerId,
          {bool activeOnly = false}) =>
      _read('/me/trainer/plans', (j) {
        final all = [for (final p in _list(j['plans'])) TrainerPlan.fromJson(p)];
        return activeOnly ? [for (final p in all) if (p.active) p] : all;
      });

  static Future<bool> savePlan(TrainerPlan plan) =>
      _write('PUT', '/me/trainer/plans', plan.toJson());

  static Future<bool> deletePlan(int id) =>
      _write('DELETE', '/me/trainer/plans/$id');

  // ---------------------------------------------------------------- scores

  static Future<Fetched<TrainerScore>> scoreOf(String trainerId) =>
      _read('/me/trainer/score', TrainerScore.fromJson);

  // ------------------------------------------------- my customers (trainer)

  /// Requests and contracts addressed to the signed-in trainer, newest first.
  static Future<Fetched<List<TrainerContract>>> myContracts() => _read(
      '/me/trainer/contracts',
      (j) =>
          [for (final c in _list(j['contracts'])) TrainerContract.fromJson(c)]);

  /// [action] is `accept`, `decline` (both from requested) or `end` (from active).
  static Future<bool> moveContract(int id, String action) =>
      _write('POST', '/me/trainer/contracts/$id', {'action': action});

  // --------------------------------------------------------------- browse

  static Future<Fetched<List<TrainerListing>>> activeTrainers() =>
      _read('/trainers', (j) {
        final out = [
          for (final l in _list(j['trainers']))
            TrainerListing(
              trainer: Trainer.fromJson(_map(l['trainer'])),
              score: TrainerScore.fromJson(_map(l['score'])),
              photoUrl: publicUrl(l['photo_path'] as String?),
              lowestPriceKrw: (l['lowest_price_krw'] as num?)?.toInt(),
            )
        ]..sort(TrainerListing.compare);
        return out;
      });

  static Future<Fetched<TrainerDetail>> detail(String trainerId) =>
      _read('/trainers/${Uri.encodeComponent(trainerId)}', detailFromJson);

  /// Split out so the parsing is testable without a server.
  static TrainerDetail detailFromJson(Map<String, dynamic> j) {
    final my = _map(j['my']);
    final contract = my['contract'] == null ? null : _map(my['contract']);
    return TrainerDetail(
      trainer: Trainer.fromJson(_map(j['trainer'])),
      score: TrainerScore.fromJson(_map(j['score'])),
      photoUrls: [
        for (final p in _list(j['photos']))
          if (publicUrl(p['storage_path'] as String?) != null)
            publicUrl(p['storage_path'] as String?)!
      ],
      plans: [for (final p in _list(j['plans'])) TrainerPlan.fromJson(p)],
      reviews: [for (final r in _list(j['reviews'])) TrainerReview.fromJson(r)],
      isMe: my['is_me'] == true,
      myContract: contract == null
          ? null
          : contractStatusFrom(contract['status'] as String?),
      myReview: my['review'] == null
          ? null
          : TrainerReview.fromJson(_map(my['review'])),
      canReview: my['can_review'] == true,
    );
  }

  /// Asks the trainer to take the signed-in user on with [plan]. No money
  /// moves — the trainer accepts or declines. The server copies the price and
  /// commission itself, so [commissionPct] is not sent.
  static Future<bool> startContract({
    required String trainerId,
    required TrainerPlan plan,
    required double commissionPct,
  }) =>
      _write('POST', '/trainers/${Uri.encodeComponent(trainerId)}/contracts',
          {'plan_id': plan.id});

  // --------------------------------------------------------------- reviews

  /// Writes or rewrites the signed-in user's one review of this trainer.
  /// Refused by the server unless the trainer accepted a contract with them.
  static Future<bool> saveReview(String trainerId,
          {required int thumb, required String body}) =>
      _write('PUT', '/trainers/${Uri.encodeComponent(trainerId)}/review',
          {'thumb': thumb, 'body': body});

  static Future<bool> deleteReview(String trainerId) =>
      _write('DELETE', '/trainers/${Uri.encodeComponent(trainerId)}/review');
}

/// A read that either reached the server (`ok`, with a possibly empty [value])
/// or did not (`!ok`). The screens need the difference: "no trainers yet" and
/// "could not ask" look identical otherwise.
class Fetched<T> {
  final bool ok;
  final T? value;

  const Fetched.ok(this.value) : ok = true;
  const Fetched.failed()
      : ok = false,
        value = null;
}
