import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/trainer.dart';
import 'auth_service.dart';

/// Supabase access for the paid tier's trainer marketplace.
///
/// Schema: `supabase/migrations/20260913_trainer_marketplace.sql` (plus
/// `20260914_trainer_storage.sql` for the photo bucket). Neither is applied to
/// the project yet, so **every call here has to survive the tables not
/// existing** — nothing throws out of this class. Reads answer with
/// [Fetched.failed] and the screens show a "준비 중" state; writes answer false.
///
/// The same holds when nobody is signed in, or when the phone is offline:
/// this is an online-only feature bolted onto a local-first app, and it must
/// never take the rest of the app down with it.
class TrainerService {
  TrainerService._();

  /// Public-read bucket, one folder per trainer.
  static const bucket = 'trainer-photos';

  static SupabaseClient? get _db {
    try {
      return Supabase.instance.client;
    } catch (_) {
      // Supabase.initialize never ran (tests, or a launch with no network)
      return null;
    }
  }

  static String? get _uid => AuthService.currentUser?.id;

  static bool get signedIn => _uid != null;

  /// Runs one query. Anything at all going wrong — signed out, offline, table
  /// missing, RLS refusing — comes back as a failure rather than an exception.
  static Future<Fetched<T>> _read<T>(
      String what, Future<T> Function(SupabaseClient db) job) async {
    final db = _db;
    if (db == null || _uid == null) return Fetched<T>.failed();
    try {
      return Fetched<T>.ok(await job(db));
    } catch (e) {
      debugPrint('[trainer] $what failed: $e');
      return Fetched<T>.failed();
    }
  }

  /// Same for writes: true only when the change reached Supabase.
  static Future<bool> _write(
      String what, Future<void> Function(SupabaseClient db) job) async {
    final db = _db;
    if (db == null || _uid == null) return false;
    try {
      await job(db);
      return true;
    } catch (e) {
      debugPrint('[trainer] $what failed: $e');
      return false;
    }
  }

  // ------------------------------------------------------------ my profile

  /// The signed-in user's own `trainers` row. `ok` with a null value means
  /// "reached Supabase, this user is not a trainer yet".
  static Future<Fetched<Trainer?>> myProfile() =>
      _read('my profile', (db) async {
        final row = await db
            .from('trainers')
            .select()
            .eq('user_id', _uid!)
            .maybeSingle();
        return row == null ? null : Trainer.fromJson(row);
      });

  /// Creates or updates the row. Status stays whatever the server says —
  /// a new row is `pending` and only an admin flips it to `active`.
  static Future<bool> saveMyProfile({
    required String displayName,
    required String bio,
    required List<String> specialties,
    required List<TrainerCert> certs,
  }) =>
      _write('save profile', (db) async {
        await db.from('trainers').upsert({
          'user_id': _uid,
          'display_name': displayName,
          'bio': bio,
          'specialties': specialties,
          'certs': [for (final c in certs) c.toJson()],
          'updated_at': DateTime.now().toIso8601String(),
        });
      });

  // ---------------------------------------------------------------- photos

  static Future<Fetched<List<TrainerPhoto>>> photos(String trainerId) =>
      _read('photos', (db) async {
        final rows = await db
            .from('trainer_photos')
            .select()
            .eq('trainer_id', trainerId)
            .order('position');
        return [
          for (final r in rows)
            TrainerPhoto.fromJson(Map<String, dynamic>.from(r as Map))
        ];
      });

  /// Uploads one picked image to `trainer-photos/<user_id>/<random>.jpg` and
  /// records it. Returns the new row, or null when either half failed.
  static Future<TrainerPhoto?> addPhoto(File file, {int position = 0}) async {
    final db = _db;
    final uid = _uid;
    if (db == null || uid == null) return null;
    final objectPath = '$uid/${_randomName()}.jpg';
    try {
      await db.storage.from(bucket).uploadBinary(
            objectPath,
            await file.readAsBytes(),
            fileOptions: const FileOptions(
                contentType: 'image/jpeg', upsert: true, cacheControl: '3600'),
          );
      final row = await db
          .from('trainer_photos')
          .insert({
            'trainer_id': uid,
            // the column keeps the bucket in front, as the migration comment says
            'storage_path': '$bucket/$objectPath',
            'position': position,
          })
          .select()
          .single();
      return TrainerPhoto.fromJson(Map<String, dynamic>.from(row));
    } catch (e) {
      debugPrint('[trainer] photo upload failed: $e');
      return null;
    }
  }

  /// Drops the row and, best effort, the object behind it. A leftover object
  /// is harmless; a leftover row would show a broken image, so the row goes
  /// first and its failure is the one that counts.
  static Future<bool> deletePhoto(TrainerPhoto photo) async {
    final ok = await _write('photo delete', (db) async {
      await db.from('trainer_photos').delete().eq('id', photo.id);
    });
    if (!ok) return false;
    try {
      await _db?.storage.from(bucket).remove([objectPathOf(photo.storagePath)]);
    } catch (e) {
      debugPrint('[trainer] photo object delete failed: $e');
    }
    return true;
  }

  /// `trainer-photos/<uid>/<file>.jpg` and `<uid>/<file>.jpg` both name the
  /// same object; the storage API wants the second form.
  static String objectPathOf(String storagePath) =>
      storagePath.startsWith('$bucket/')
          ? storagePath.substring(bucket.length + 1)
          : storagePath;

  /// Browser-loadable URL for a stored path. Null when Supabase is not up.
  static String? publicUrl(String storagePath) {
    final db = _db;
    if (db == null || storagePath.isEmpty) return null;
    try {
      return db.storage.from(bucket).getPublicUrl(objectPathOf(storagePath));
    } catch (e) {
      debugPrint('[trainer] public url failed: $e');
      return null;
    }
  }

  // ----------------------------------------------------------------- plans

  /// The trainer's price list. [activeOnly] for what customers may buy.
  static Future<Fetched<List<TrainerPlan>>> plans(String trainerId,
          {bool activeOnly = false}) =>
      _read('plans', (db) async {
        var q = db.from('trainer_plans').select().eq('trainer_id', trainerId);
        if (activeOnly) q = q.eq('active', true);
        final rows = await q.order('price_krw');
        return [
          for (final r in rows)
            TrainerPlan.fromJson(Map<String, dynamic>.from(r as Map))
        ];
      });

  /// Insert when `plan.id == 0`, update otherwise. Prices are the trainer's
  /// own, so nothing here validates them beyond the column's `>= 0` check.
  static Future<bool> savePlan(TrainerPlan plan) =>
      _write('save plan', (db) async {
        final body = plan.toJson()..['trainer_id'] = _uid;
        if (plan.id == 0) {
          await db.from('trainer_plans').insert(body);
        } else {
          await db.from('trainer_plans').update(body).eq('id', plan.id);
        }
      });

  static Future<bool> deletePlan(int id) => _write('delete plan', (db) async {
        await db.from('trainer_plans').delete().eq('id', id);
      });

  // ---------------------------------------------------------------- scores

  /// The `trainer_scores` view — counted reviews, score, two-down count.
  /// This is the *only* thing a trainer learns about their reviews.
  static Future<Fetched<TrainerScore>> scoreOf(String trainerId) =>
      _read('score', (db) async {
        final row = await db
            .from('trainer_scores')
            .select()
            .eq('trainer_id', trainerId)
            .maybeSingle();
        return row == null
            ? TrainerScore(trainerId: trainerId)
            : TrainerScore.fromJson(Map<String, dynamic>.from(row));
      });

  // -------------------------------------------------------------- discover

  /// Cards for "트레이너 찾기". RLS already hides everything but active rows
  /// and your own, so the status filter here is the second lock on the same
  /// door: a pending or hidden trainer must never reach the list.
  static Future<Fetched<List<TrainerListing>>> activeTrainers() =>
      _read('trainer list', (db) async {
        final rows =
            await db.from('trainers').select().eq('status', 'active');
        final trainers = [
          for (final r in rows)
            Trainer.fromJson(Map<String, dynamic>.from(r as Map))
        ]..removeWhere((t) => t.status != TrainerStatus.active);
        if (trainers.isEmpty) return <TrainerListing>[];

        final ids = [for (final t in trainers) t.userId];
        final scores = <String, TrainerScore>{};
        final firstPhoto = <String, String>{};
        final lowest = <String, int>{};

        // Three small lookups joined on the phone — cheaper to reason about
        // than one nested select, and each failure is survivable on its own.
        try {
          final rows =
              await db.from('trainer_scores').select().inFilter('trainer_id', ids);
          for (final r in rows) {
            final s = TrainerScore.fromJson(Map<String, dynamic>.from(r as Map));
            scores[s.trainerId] = s;
          }
        } catch (e) {
          debugPrint('[trainer] scores skipped: $e');
        }
        try {
          final rows = await db
              .from('trainer_photos')
              .select()
              .inFilter('trainer_id', ids)
              .order('position');
          for (final r in rows) {
            final p = TrainerPhoto.fromJson(Map<String, dynamic>.from(r as Map));
            firstPhoto.putIfAbsent(p.trainerId, () => p.storagePath);
          }
        } catch (e) {
          debugPrint('[trainer] photos skipped: $e');
        }
        try {
          final rows = await db
              .from('trainer_plans')
              .select()
              .inFilter('trainer_id', ids)
              .eq('active', true);
          for (final r in rows) {
            final p = TrainerPlan.fromJson(Map<String, dynamic>.from(r as Map));
            final now = lowest[p.trainerId];
            if (now == null || p.priceKrw < now) lowest[p.trainerId] = p.priceKrw;
          }
        } catch (e) {
          debugPrint('[trainer] plans skipped: $e');
        }

        final listings = [
          for (final t in trainers)
            TrainerListing(
              trainer: t,
              score: scores[t.userId] ?? TrainerScore(trainerId: t.userId),
              photoUrl: firstPhoto[t.userId] == null
                  ? null
                  : publicUrl(firstPhoto[t.userId]!),
              lowestPriceKrw: lowest[t.userId],
            )
        ]..sort(TrainerListing.compare);
        return listings;
      });

  /// Profile + photos + price list + score for one trainer.
  static Future<Fetched<TrainerDetail>> detail(String trainerId) =>
      _read('trainer detail', (db) async {
        final row = await db
            .from('trainers')
            .select()
            .eq('user_id', trainerId)
            .single();
        final trainer = Trainer.fromJson(Map<String, dynamic>.from(row));
        final photoRows = await db
            .from('trainer_photos')
            .select()
            .eq('trainer_id', trainerId)
            .order('position');
        final planRows = await db
            .from('trainer_plans')
            .select()
            .eq('trainer_id', trainerId)
            .eq('active', true)
            .order('price_krw');
        final score = await scoreOf(trainerId);
        return TrainerDetail(
          trainer: trainer,
          score: score.value ?? TrainerScore(trainerId: trainerId),
          photoUrls: [
            for (final r in photoRows)
              ?publicUrl((r as Map)['storage_path'] as String? ?? '')
          ],
          plans: [
            for (final r in planRows)
              TrainerPlan.fromJson(Map<String, dynamic>.from(r as Map))
          ],
        );
      });

  // ------------------------------------------------------------- contracts

  /// Phase 1 stops here: the row is created as `pending_payment` and nothing
  /// moves it on. Phase 2 adds the PG call that turns it `active`, so this is
  /// deliberately a one-way stub — there is no contract management UI yet.
  static Future<bool> startContract({
    required String trainerId,
    required TrainerPlan plan,
    required double commissionPct,
  }) =>
      _write('start contract', (db) async {
        await db.from('contracts').insert({
          'customer_id': _uid,
          'trainer_id': trainerId,
          'plan_id': plan.id == 0 ? null : plan.id,
          'price_krw': plan.priceKrw,
          'commission_pct': commissionPct,
          'status': 'pending_payment',
        });
      });

  static String _randomName() {
    final r = Random.secure();
    final bytes = [for (var i = 0; i < 16; i++) r.nextInt(256)];
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}

/// A read that either reached Supabase (`ok`, with a possibly empty [value])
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
