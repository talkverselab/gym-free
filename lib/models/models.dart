/// Core data models. Everything serializes to plain JSON for local storage.
library;

import '../core/text.dart';
import '../logic/level_model.dart';

enum Equipment { none, band, dumbbell, mat, bar, kettlebell, machine }

enum Goal { strength, weightLoss, endurance, habit }

enum CountMode { reps, time }

/// Which joint angle drives the rep state machine.
enum TrackJoint { knee, elbow, hip }

/// ACSM 2026 movement frame: every training week should cover upper and lower
/// body in both the pushing and the pulling direction, plus core work.
enum MovementPattern {
  upperPush,
  upperPull,
  lowerPush,
  lowerPull,
  core,
  cardio,
}

/// Finer body-part tag used to build 3/4/5-way splits.
enum BodyPart {
  chest,
  back,
  shoulders,
  biceps,
  triceps,
  legs,
  glutes,
  core,
  cardio,
}

class RepSpec {
  final TrackJoint joint;

  /// Angle (degrees) below which we consider the "bottom" of the rep.
  final double downAngle;

  /// Angle above which we consider the "top" (extended) position.
  final double upAngle;

  const RepSpec({
    required this.joint,
    required this.downAngle,
    required this.upAngle,
  });
}

class ExerciseDef {
  final String id;
  final String nameKo;
  final String nameEn;
  final Equipment equipment;
  final CountMode countMode;
  final MovementPattern pattern;
  final BodyPart part;
  final List<String> musclesKo;
  final List<String> musclesEn;
  final String guideKo;
  final String guideEn;
  final int difficulty; // 1..5
  final RepSpec? repSpec; // null => no auto counting (manual / timer)
  final bool lowerBody;
  final bool core;

  /// Load is external and worth logging (machines, barbells, dumbbells).
  final bool weighted;

  /// Part of the "every gym has one" machine list that is pre-selected.
  final bool commonGym;

  const ExerciseDef({
    required this.id,
    required this.nameKo,
    required this.nameEn,
    required this.equipment,
    required this.countMode,
    required this.pattern,
    required this.part,
    required this.musclesKo,
    required this.musclesEn,
    required this.guideKo,
    required this.guideEn,
    required this.difficulty,
    this.repSpec,
    this.lowerBody = false,
    this.core = false,
    this.weighted = false,
    this.commonGym = false,
  });

  /// For display: Korean breaks only between words (core/text.dart).
  /// Search and storage use [nameKo]/[nameEn] directly.
  String name(bool ko) => ko ? keepWords(nameKo) : nameEn;
  String guide(bool ko) => ko ? keepWords(guideKo) : guideEn;

  /// The guide split for display: one sentence per line, then the optional
  /// "쉽게:" / "어렵게:" (Easier: / Harder:) variations as their own rows.
  GuideParts guideParts(bool ko) => GuideParts.parse(ko ? guideKo : guideEn);
  List<String> muscles(bool ko) =>
      ko ? [for (final m in musclesKo) keepWords(m)] : musclesEn;
}

class UserProfile {
  double heightCm;
  double weightKg;

  /// Age typed in directly. Ignored once [birthDate] is known.
  int enteredAge;

  /// Set when the user gave a birth date instead of a number, so the age
  /// stays right as birthdays pass.
  DateTime? birthDate;
  String sex; // 'm' | 'f'
  Goal goal;
  int daysPerWeek;
  int minutesPerSession;
  Set<Equipment> equipment;
  int maxPushups;
  int maxSquats;

  /// Months of training accumulated over a lifetime, however scattered.
  /// Null until the user answers — older profiles never asked.
  int? monthsTrained;

  /// Weeks since the last stretch of regular training. Drives the experience
  /// decay and the return-to-training ramp.
  int layoffWeeks;

  UserProfile({
    required this.heightCm,
    required this.weightKg,
    required int age,
    this.birthDate,
    required this.sex,
    required this.goal,
    required this.daysPerWeek,
    required this.minutesPerSession,
    required this.equipment,
    required this.maxPushups,
    required this.maxSquats,
    this.monthsTrained,
    this.layoffWeeks = 0,
  }) : enteredAge = age;

  /// 만 나이 — completed years, the only age Korea has used officially since
  /// 2023 and the one ACSM's 65+ guidance means.
  int get age {
    final b = birthDate;
    if (b == null) return enteredAge;
    final now = DateTime.now();
    final hadBirthday =
        now.month > b.month || (now.month == b.month && now.day >= b.day);
    return now.year - b.year - (hadBirthday ? 0 : 1);
  }

  static int ageOn(DateTime birth, DateTime today) {
    final hadBirthday =
        today.month > birth.month ||
        (today.month == birth.month && today.day >= birth.day);
    return today.year - birth.year - (hadBirthday ? 0 : 1);
  }

  /// What the body can do today — drives sets and reps.
  int get capacityLevel =>
      LevelModel.capacityLevel(maxPushups: maxPushups, maxSquats: maxSquats);

  /// Whether the training-history question has been answered.
  bool get experienceKnown => monthsTrained != null;

  /// How long the user has trained, decayed by any layoff — drives which
  /// exercises they can be trusted with. Falls back to capacity when the user
  /// has not said, so an unanswered question never drags the level down.
  int get experienceLevel => monthsTrained == null
      ? capacityLevel
      : LevelModel.experienceLevel(
          monthsTrained: monthsTrained!,
          layoffWeeks: layoffWeeks,
        );

  /// Coming back from a long break: same exercises, less volume, for a while.
  bool get isReturning => LevelModel.isReturning(layoffWeeks: layoffWeeks);

  /// The single number shown in the UI: what you can do, nudged by what you
  /// know. Capacity leads, because that is what limits today's session.
  int get level =>
      ((capacityLevel * 2 + experienceLevel) / 3).round().clamp(1, 5);

  Map<String, dynamic> toJson() => {
    'heightCm': heightCm,
    'weightKg': weightKg,
    'age': enteredAge,
    'birthDate': birthDate?.toIso8601String(),
    'sex': sex,
    'goal': goal.name,
    'daysPerWeek': daysPerWeek,
    'minutesPerSession': minutesPerSession,
    'equipment': equipment.map((e) => e.name).toList(),
    'maxPushups': maxPushups,
    'maxSquats': maxSquats,
    'monthsTrained': monthsTrained,
    'layoffWeeks': layoffWeeks,
  };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
    heightCm: (j['heightCm'] as num).toDouble(),
    weightKg: (j['weightKg'] as num).toDouble(),
    age: j['age'] as int,
    birthDate: j['birthDate'] == null
        ? null
        : DateTime.tryParse(j['birthDate'] as String),
    sex: j['sex'] as String,
    goal: Goal.values.firstWhere((g) => g.name == j['goal']),
    daysPerWeek: j['daysPerWeek'] as int,
    minutesPerSession: j['minutesPerSession'] as int,
    equipment: ((j['equipment'] as List?) ?? [])
        .map((e) => Equipment.values.firstWhere((v) => v.name == e))
        .toSet(),
    maxPushups: j['maxPushups'] as int,
    maxSquats: j['maxSquats'] as int,
    monthsTrained: j['monthsTrained'] as int?,
    layoffWeeks: (j['layoffWeeks'] ?? 0) as int,
  );
}

class PlannedExercise {
  final String exerciseId;
  final int sets;
  final int targetReps; // for CountMode.reps
  final int targetTimeSec; // for CountMode.time

  const PlannedExercise({
    required this.exerciseId,
    required this.sets,
    this.targetReps = 0,
    this.targetTimeSec = 0,
  });

  Map<String, dynamic> toJson() => {
    'exerciseId': exerciseId,
    'sets': sets,
    'targetReps': targetReps,
    'targetTimeSec': targetTimeSec,
  };

  factory PlannedExercise.fromJson(Map<String, dynamic> j) => PlannedExercise(
    exerciseId: j['exerciseId'] as String,
    sets: j['sets'] as int,
    targetReps: (j['targetReps'] ?? 0) as int,
    targetTimeSec: (j['targetTimeSec'] ?? 0) as int,
  );
}

class PlanDay {
  final int weekday; // DateTime.monday..sunday (1..7)
  final String focusKey; // strings key: focusFullBody etc.
  final List<PlannedExercise> items;

  const PlanDay({
    required this.weekday,
    required this.focusKey,
    required this.items,
  });

  Map<String, dynamic> toJson() => {
    'weekday': weekday,
    'focusKey': focusKey,
    'items': items.map((e) => e.toJson()).toList(),
  };

  factory PlanDay.fromJson(Map<String, dynamic> j) => PlanDay(
    weekday: j['weekday'] as int,
    focusKey: j['focusKey'] as String,
    items: (j['items'] as List)
        .map((e) => PlannedExercise.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

class WorkoutPlan {
  final DateTime created;
  final int level;
  final List<PlanDay> days;

  const WorkoutPlan({
    required this.created,
    required this.level,
    required this.days,
  });

  PlanDay? dayFor(DateTime date) {
    for (final d in days) {
      if (d.weekday == date.weekday) return d;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
    'created': created.toIso8601String(),
    'level': level,
    'days': days.map((d) => d.toJson()).toList(),
  };

  factory WorkoutPlan.fromJson(Map<String, dynamic> j) => WorkoutPlan(
    created: DateTime.parse(j['created'] as String),
    level: j['level'] as int,
    days: (j['days'] as List)
        .map((d) => PlanDay.fromJson(d as Map<String, dynamic>))
        .toList(),
  );
}

class SetRecord {
  final int reps; // for time mode, seconds held
  final double durationSec;
  final double restAfterSec;

  const SetRecord({
    required this.reps,
    required this.durationSec,
    required this.restAfterSec,
  });

  Map<String, dynamic> toJson() => {
    'reps': reps,
    'durationSec': durationSec,
    'restAfterSec': restAfterSec,
  };

  factory SetRecord.fromJson(Map<String, dynamic> j) => SetRecord(
    reps: j['reps'] as int,
    durationSec: (j['durationSec'] as num).toDouble(),
    restAfterSec: (j['restAfterSec'] as num).toDouble(),
  );
}

class ExerciseResult {
  final String exerciseId;
  final int targetReps;
  final List<SetRecord> sets;
  final String? poseFile; // relative filename of the gzip motion recording

  /// How the person rated the four check items afterwards: key =
  /// posture / force / breath / muscle, value = 0 minded, 1 missed, 2 unsure.
  /// Null when the check was skipped.
  final Map<String, int>? selfCheck;

  /// What the camera noticed: form check key -> how many times.
  final Map<String, int>? form;

  const ExerciseResult({
    required this.exerciseId,
    required this.targetReps,
    required this.sets,
    this.poseFile,
    this.selfCheck,
    this.form,
  });

  int get totalReps => sets.fold(0, (a, s) => a + s.reps);

  ExerciseResult withChecks({
    Map<String, int>? selfCheck,
    Map<String, int>? form,
  }) => ExerciseResult(
    exerciseId: exerciseId,
    targetReps: targetReps,
    sets: sets,
    poseFile: poseFile,
    selfCheck: selfCheck ?? this.selfCheck,
    form: form ?? this.form,
  );

  Map<String, dynamic> toJson() => {
    'exerciseId': exerciseId,
    'targetReps': targetReps,
    'sets': sets.map((s) => s.toJson()).toList(),
    'poseFile': poseFile,
    if (selfCheck != null) 'selfCheck': selfCheck,
    if (form != null && form!.isNotEmpty) 'form': form,
  };

  factory ExerciseResult.fromJson(Map<String, dynamic> j) => ExerciseResult(
    exerciseId: j['exerciseId'] as String,
    targetReps: (j['targetReps'] ?? 0) as int,
    sets: (j['sets'] as List)
        .map((s) => SetRecord.fromJson(s as Map<String, dynamic>))
        .toList(),
    poseFile: j['poseFile'] as String?,
    selfCheck: (j['selfCheck'] as Map?)?.map(
      (k, v) => MapEntry('$k', (v as num).toInt()),
    ),
    form: (j['form'] as Map?)?.map(
      (k, v) => MapEntry('$k', (v as num).toInt()),
    ),
  );
}

class WorkoutSession {
  final String id;
  final DateTime date;
  final List<ExerciseResult> exercises;
  final int totalDurationSec;

  const WorkoutSession({
    required this.id,
    required this.date,
    required this.exercises,
    required this.totalDurationSec,
  });

  int get totalReps => exercises.fold(0, (a, e) => a + e.totalReps);

  double get avgRestSec {
    final rests = exercises
        .expand((e) => e.sets)
        .map((s) => s.restAfterSec)
        .where((r) => r > 0)
        .toList();
    if (rests.isEmpty) return 0;
    return rests.reduce((a, b) => a + b) / rests.length;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'exercises': exercises.map((e) => e.toJson()).toList(),
    'totalDurationSec': totalDurationSec,
  };

  factory WorkoutSession.fromJson(Map<String, dynamic> j) => WorkoutSession(
    id: j['id'] as String,
    date: DateTime.parse(j['date'] as String),
    exercises: (j['exercises'] as List)
        .map((e) => ExerciseResult.fromJson(e as Map<String, dynamic>))
        .toList(),
    totalDurationSec: j['totalDurationSec'] as int,
  );
}

class GuideParts {
  final List<String> steps;
  final String? easier;
  final String? harder;
  const GuideParts(this.steps, this.easier, this.harder);

  static final _easy = RegExp(r'(쉽게|Easier):');
  static final _hard = RegExp(r'(어렵게|Harder):');

  factory GuideParts.parse(String text) {
    var body = text;
    String? easier, harder;
    final h = _hard.firstMatch(body);
    if (h != null) {
      harder = body.substring(h.end).trim();
      body = body.substring(0, h.start);
    }
    final e = _easy.firstMatch(body);
    if (e != null) {
      easier = body.substring(e.end).trim();
      body = body.substring(0, e.start);
    }
    final steps = body
        .trim()
        .split(RegExp(r'(?<=[.!?])\s+'))
        .where((x) => x.trim().isNotEmpty)
        .toList();
    return GuideParts(steps, easier, harder);
  }
}
