import 'dart:io';

import '../models/trainer.dart';
import 'auth_service.dart';

/// Server access for the paid tier's trainer marketplace — **not wired up**.
///
/// The marketplace schema (`3f29d2e:supabase/migrations/20260913_trainer_marketplace.sql`,
/// `20260914_trainer_storage.sql`) was never applied, and on 2026-10-26 the app
/// left Supabase for the Gym Free API Worker (`cloudflare/`, D1 `gymfree-db`).
/// Until the marketplace gets its own Worker routes (+ R2 bucket for photos),
/// every read here answers [Fetched.failed] — the screens show their "준비 중"
/// state — and every write answers false. The Supabase query code this
/// replaced is in git history (`3f29d2e:lib/services/trainer_service.dart`).
class TrainerService {
  TrainerService._();

  /// Photo folder name, one sub-folder per trainer.
  static const bucket = 'trainer-photos';

  static bool get signedIn => AuthService.signedIn;

  static Future<Fetched<T>> _notYet<T>() async => Fetched<T>.failed();

  // ------------------------------------------------------------ my profile

  static Future<Fetched<Trainer?>> myProfile() => _notYet();

  static Future<bool> saveMyProfile({
    required String displayName,
    required String bio,
    required List<String> specialties,
    required List<TrainerCert> certs,
  }) async =>
      false;

  // ---------------------------------------------------------------- photos

  static Future<Fetched<List<TrainerPhoto>>> photos(String trainerId) =>
      _notYet();

  static Future<TrainerPhoto?> addPhoto(File file, {int position = 0}) async =>
      null;

  static Future<bool> deletePhoto(TrainerPhoto photo) async => false;

  /// `trainer-photos/<uid>/x.jpg` and `<uid>/x.jpg` name the same object.
  static String objectPathOf(String storagePath) =>
      storagePath.startsWith('$bucket/')
          ? storagePath.substring(bucket.length + 1)
          : storagePath;

  /// Browser-loadable URL for a stored path. Null while there is no store.
  static String? publicUrl(String storagePath) => null;

  // ----------------------------------------------------------------- plans

  static Future<Fetched<List<TrainerPlan>>> plans(String trainerId,
          {bool activeOnly = false}) =>
      _notYet();

  static Future<bool> savePlan(TrainerPlan plan) async => false;

  static Future<bool> deletePlan(int id) async => false;

  // ---------------------------------------------------------------- scores

  static Future<Fetched<TrainerScore>> scoreOf(String trainerId) => _notYet();

  // --------------------------------------------------------------- browse

  static Future<Fetched<List<TrainerListing>>> activeTrainers() => _notYet();

  static Future<Fetched<TrainerDetail>> detail(String trainerId) => _notYet();

  static Future<bool> startContract({
    required String trainerId,
    required TrainerPlan plan,
    required double commissionPct,
  }) async =>
      false;
}

/// A read that either reached the server (`ok`, with a possibly empty [value])
/// or did not (`!ok`). The screens need the difference: "no trainers yet" and
/// "the marketplace tables are not deployed" look identical otherwise.
class Fetched<T> {
  final bool ok;
  final T? value;

  const Fetched.ok(this.value) : ok = true;
  const Fetched.failed()
      : ok = false,
        value = null;
}
