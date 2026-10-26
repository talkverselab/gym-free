/// Paid tier — trainer marketplace models.
///
/// These mirror `3f29d2e:supabase/migrations/20260913_trainer_marketplace.sql` one to
/// one, so every field name here is the column name. Design notes live in
/// `docs/paid-trainer-marketplace.md`.
///
/// One rule is baked into the types: **a trainer never sees review bodies.**
/// There is no `Review` model in this file at all — trainers only ever get
/// [TrainerScore], which is the read-only `trainer_scores` view.
library;

/// Registered → waiting for an admin, visible in the list, or off the list
/// (5+ two-thumbs-down, a break, or an admin).
enum TrainerStatus { pending, active, hidden }

/// Basic → good reputation → master. Recomputed nightly server-side so the
/// badge does not flap with every review.
enum TrainerTier { basic, reputable, master }

TrainerStatus _statusFrom(String? s) => switch (s) {
      'active' => TrainerStatus.active,
      'hidden' => TrainerStatus.hidden,
      _ => TrainerStatus.pending,
    };

TrainerTier _tierFrom(String? s) => switch (s) {
      'master' => TrainerTier.master,
      'reputable' => TrainerTier.reputable,
      _ => TrainerTier.basic,
    };

/// Ordering weight for the list: master first, then reputable, then basic.
int tierRank(TrainerTier t) => switch (t) {
      TrainerTier.master => 2,
      TrainerTier.reputable => 1,
      TrainerTier.basic => 0,
    };

double _toDouble(Object? v, [double fallback = 0]) => switch (v) {
      num n => n.toDouble(),
      String s => double.tryParse(s) ?? fallback,
      _ => fallback,
    };

int _toInt(Object? v, [int fallback = 0]) => switch (v) {
      num n => n.toInt(),
      String s => int.tryParse(s) ?? fallback,
      _ => fallback,
    };

/// One line of the trainer's `certs` jsonb. `verified` is set by an admin.
class TrainerCert {
  final String name;
  final String issuer;
  final bool verified;

  const TrainerCert({
    required this.name,
    this.issuer = '',
    this.verified = false,
  });

  Map<String, dynamic> toJson() =>
      {'name': name, 'issuer': issuer, 'verified': verified};

  factory TrainerCert.fromJson(Map<String, dynamic> j) => TrainerCert(
        name: (j['name'] ?? '') as String,
        issuer: (j['issuer'] ?? '') as String,
        verified: j['verified'] == true,
      );
}

/// A row of `trainers`. The primary key is the auth user id — being a trainer
/// is a role added to the ordinary account, not a separate login.
class Trainer {
  final String userId;
  final String displayName;
  final String bio;
  final List<String> specialties;
  final List<TrainerCert> certs;
  final TrainerStatus status;
  final TrainerTier tier;
  final double commissionPct;

  const Trainer({
    required this.userId,
    required this.displayName,
    this.bio = '',
    this.specialties = const [],
    this.certs = const [],
    this.status = TrainerStatus.pending,
    this.tier = TrainerTier.basic,
    this.commissionPct = 15,
  });

  Trainer copyWith({
    String? displayName,
    String? bio,
    List<String>? specialties,
    List<TrainerCert>? certs,
  }) =>
      Trainer(
        userId: userId,
        displayName: displayName ?? this.displayName,
        bio: bio ?? this.bio,
        specialties: specialties ?? this.specialties,
        certs: certs ?? this.certs,
        status: status,
        tier: tier,
        commissionPct: commissionPct,
      );

  /// Only the columns the app is allowed to write. Status, tier and the
  /// commission rate move server-side (activation is an admin decision), so
  /// they are deliberately absent.
  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'display_name': displayName,
        'bio': bio,
        'specialties': specialties,
        'certs': [for (final c in certs) c.toJson()],
      };

  factory Trainer.fromJson(Map<String, dynamic> j) => Trainer(
        userId: (j['user_id'] ?? '') as String,
        displayName: (j['display_name'] ?? '') as String,
        bio: (j['bio'] ?? '') as String,
        specialties: [
          for (final s in (j['specialties'] as List? ?? const [])) '$s'
        ],
        certs: [
          for (final c in (j['certs'] as List? ?? const []))
            TrainerCert.fromJson(Map<String, dynamic>.from(c as Map))
        ],
        status: _statusFrom(j['status'] as String?),
        tier: _tierFrom(j['tier'] as String?),
        commissionPct: _toDouble(j['commission_pct'], 15),
      );
}

/// A row of `trainer_photos`. [storagePath] is what the column holds; it may
/// or may not carry the bucket name in front, so the service normalises it.
class TrainerPhoto {
  final int id;
  final String trainerId;
  final String storagePath;
  final int position;

  const TrainerPhoto({
    required this.id,
    required this.trainerId,
    required this.storagePath,
    this.position = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'trainer_id': trainerId,
        'storage_path': storagePath,
        'position': position,
      };

  factory TrainerPhoto.fromJson(Map<String, dynamic> j) => TrainerPhoto(
        id: _toInt(j['id']),
        trainerId: (j['trainer_id'] ?? '') as String,
        storagePath: (j['storage_path'] ?? '') as String,
        position: _toInt(j['position']),
      );
}

/// A row of `trainer_plans`. **The trainer sets the price**, not the platform.
/// [sessions] null means "as many as fit in [weeks]".
class TrainerPlan {
  final int id;
  final String trainerId;
  final String title;
  final String description;
  final int priceKrw;
  final int weeks;
  final int? sessions;
  final bool active;

  const TrainerPlan({
    required this.id,
    required this.trainerId,
    required this.title,
    this.description = '',
    this.priceKrw = 0,
    this.weeks = 4,
    this.sessions,
    this.active = true,
  });

  TrainerPlan copyWith({
    String? title,
    String? description,
    int? priceKrw,
    int? weeks,
    int? sessions,
    bool clearSessions = false,
    bool? active,
  }) =>
      TrainerPlan(
        id: id,
        trainerId: trainerId,
        title: title ?? this.title,
        description: description ?? this.description,
        priceKrw: priceKrw ?? this.priceKrw,
        weeks: weeks ?? this.weeks,
        sessions: clearSessions ? null : (sessions ?? this.sessions),
        active: active ?? this.active,
      );

  /// `id` is left out when it is 0 — the column is `generated always as
  /// identity`, so a new row must not carry one.
  Map<String, dynamic> toJson() => {
        if (id != 0) 'id': id,
        'trainer_id': trainerId,
        'title': title,
        'description': description,
        'price_krw': priceKrw,
        'weeks': weeks,
        'sessions': sessions,
        'active': active,
      };

  factory TrainerPlan.fromJson(Map<String, dynamic> j) => TrainerPlan(
        id: _toInt(j['id']),
        trainerId: (j['trainer_id'] ?? '') as String,
        title: (j['title'] ?? '') as String,
        description: (j['description'] ?? '') as String,
        priceKrw: _toInt(j['price_krw']),
        weeks: _toInt(j['weeks'], 4),
        sessions: j['sessions'] == null ? null : _toInt(j['sessions']),
        active: j['active'] != false,
      );
}

/// A row of the `trainer_scores` view: what a trainer is allowed to know
/// about their reviews — how many counted, the score, how many two-downs.
/// Never the text.
class TrainerScore {
  final String trainerId;
  final int countedReviews;
  final int twoDownCount;
  final double score;

  const TrainerScore({
    required this.trainerId,
    this.countedReviews = 0,
    this.twoDownCount = 0,
    this.score = 7.5,
  });

  Map<String, dynamic> toJson() => {
        'trainer_id': trainerId,
        'counted_reviews': countedReviews,
        'two_down_count': twoDownCount,
        'score': score,
      };

  factory TrainerScore.fromJson(Map<String, dynamic> j) => TrainerScore(
        trainerId: (j['trainer_id'] ?? '') as String,
        countedReviews: _toInt(j['counted_reviews']),
        twoDownCount: _toInt(j['two_down_count']),
        // a trainer with no reviews starts neutral, same prior as the view
        score: _toDouble(j['score'], 7.5),
      );
}

/// The specialty tags a trainer can pick. Stored as these ids in
/// `trainers.specialties`; the visible label comes from `S.t('trSpec_<id>')`.
const kTrainerSpecialties = <String>[
  'bodyweight',
  'machine',
  'strength',
  'diet',
  'rehab',
  'posture',
  'senior',
  'cardio',
];

/// What one card in "트레이너 찾기" needs: the profile plus the three numbers
/// that are computed elsewhere (score view, photos, plans).
class TrainerListing {
  final Trainer trainer;
  final TrainerScore score;
  final String? photoUrl;

  /// Cheapest active plan, or null when the trainer has none yet.
  final int? lowestPriceKrw;

  const TrainerListing({
    required this.trainer,
    required this.score,
    this.photoUrl,
    this.lowestPriceKrw,
  });

  /// Master first, then reputable, then basic; inside a tier, by score.
  static int compare(TrainerListing a, TrainerListing b) {
    final byTier =
        tierRank(b.trainer.tier).compareTo(tierRank(a.trainer.tier));
    if (byTier != 0) return byTier;
    final byScore = b.score.score.compareTo(a.score.score);
    if (byScore != 0) return byScore;
    return a.trainer.displayName.compareTo(b.trainer.displayName);
  }
}

/// Everything the detail screen shows. Note what is missing: review text.
/// The customer who wrote a review can read it; nobody else can, and the app
/// has no screen that would.
class TrainerDetail {
  final Trainer trainer;
  final TrainerScore score;
  final List<String> photoUrls;
  final List<TrainerPlan> plans;

  const TrainerDetail({
    required this.trainer,
    required this.score,
    this.photoUrls = const [],
    this.plans = const [],
  });

  int? get lowestPriceKrw {
    final prices = [for (final p in plans) if (p.active) p.priceKrw]..sort();
    return prices.isEmpty ? null : prices.first;
  }
}
