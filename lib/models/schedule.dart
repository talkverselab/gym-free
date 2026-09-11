/// Models for the ACSM 2026 schedule builder and the "what I actually did"
/// performance log. Kept separate from [WorkoutPlan] so the camera-driven
/// session flow stays untouched.
library;

import 'models.dart';

/// Which of the three training tracks the user picked.
enum TrainingMode {
  /// Pure bodyweight, nothing needed.
  bodyweight,

  /// Bodyweight plus small home gear (band / dumbbell / mat / bar).
  bodyweightGear,

  /// Commercial gym machines and free weights.
  machine,
}

/// Training split. ACSM allows any split as long as each muscle group is
/// trained 2+ times a week where possible and gets 48 h between sessions.
enum SplitType { split3, split4, split5 }

extension SplitTypeX on SplitType {
  int get days => switch (this) {
        SplitType.split3 => 3,
        SplitType.split4 => 4,
        SplitType.split5 => 5,
      };

  String get labelKey => switch (this) {
        SplitType.split3 => 'split3',
        SplitType.split4 => 'split4',
        SplitType.split5 => 'split5',
      };
}

/// An outdoor / sport session the user schedules alongside the split.
class SideSession {
  final String activityId;

  /// DateTime.monday..sunday
  final int weekday;
  final int minutes;

  const SideSession({
    required this.activityId,
    required this.weekday,
    required this.minutes,
  });

  SideSession copyWith({String? activityId, int? weekday, int? minutes}) =>
      SideSession(
        activityId: activityId ?? this.activityId,
        weekday: weekday ?? this.weekday,
        minutes: minutes ?? this.minutes,
      );

  Map<String, dynamic> toJson() =>
      {'activityId': activityId, 'weekday': weekday, 'minutes': minutes};

  factory SideSession.fromJson(Map<String, dynamic> j) => SideSession(
        activityId: j['activityId'] as String,
        weekday: (j['weekday'] ?? DateTime.saturday) as int,
        minutes: (j['minutes'] ?? 60) as int,
      );
}

/// The user's answers in the schedule setup wizard.
class ScheduleConfig {
  final TrainingMode mode;
  final SplitType split;

  /// Home gear owned, used when [mode] is [TrainingMode.bodyweightGear].
  final Set<Equipment> gear;

  /// Machine ids available at the gym, used when [mode] is
  /// [TrainingMode.machine].
  final Set<String> machineIds;

  final Goal goal;
  final int minutesPerSession;

  /// 1..5 fitness level, taken from the profile self-test.
  final int level;

  /// ACSM prescribes a higher rep / lower load range for adults 65+.
  final int age;

  /// Training weekdays (DateTime.monday..sunday) the user picked. Empty means
  /// "use the split's default spread".
  final List<int> weekdays;

  /// Hiking, climbing, a run outside — scheduled next to the split.
  final List<SideSession> sideSessions;

  /// How many times the split runs in a week. ACSM 2026 asks for every major
  /// muscle group 2+ times a week, which a 3-way split only reaches when it is
  /// run twice (6 training days).
  final int cyclesPerWeek;

  const ScheduleConfig({
    required this.mode,
    required this.split,
    required this.goal,
    required this.minutesPerSession,
    required this.level,
    this.age = 30,
    this.gear = const {},
    this.machineIds = const {},
    this.weekdays = const [],
    this.sideSessions = const [],
    this.cyclesPerWeek = 1,
  });

  /// Training days a week = split length x cycles.
  int get trainingDays => split.days * cyclesPerWeek;

  /// How many times each muscle group is trained per week.
  int get weeklyFrequency => cyclesPerWeek;

  /// ACSM 2026 asks for 2+ sessions per muscle group per week.
  bool get meetsAcsmFrequency => weeklyFrequency >= 2;

  ScheduleConfig copyWith({
    TrainingMode? mode,
    SplitType? split,
    Set<Equipment>? gear,
    Set<String>? machineIds,
    Goal? goal,
    int? minutesPerSession,
    int? level,
    int? age,
    List<int>? weekdays,
    List<SideSession>? sideSessions,
    int? cyclesPerWeek,
  }) =>
      ScheduleConfig(
        mode: mode ?? this.mode,
        split: split ?? this.split,
        gear: gear ?? this.gear,
        machineIds: machineIds ?? this.machineIds,
        goal: goal ?? this.goal,
        minutesPerSession: minutesPerSession ?? this.minutesPerSession,
        level: level ?? this.level,
        age: age ?? this.age,
        weekdays: weekdays ?? this.weekdays,
        sideSessions: sideSessions ?? this.sideSessions,
        cyclesPerWeek: cyclesPerWeek ?? this.cyclesPerWeek,
      );

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'split': split.name,
        'gear': gear.map((e) => e.name).toList(),
        'machineIds': machineIds.toList(),
        'goal': goal.name,
        'minutesPerSession': minutesPerSession,
        'level': level,
        'age': age,
        'weekdays': weekdays,
        'sideSessions': sideSessions.map((e) => e.toJson()).toList(),
        'cyclesPerWeek': cyclesPerWeek,
      };

  factory ScheduleConfig.fromJson(Map<String, dynamic> j) => ScheduleConfig(
        mode: TrainingMode.values.firstWhere((m) => m.name == j['mode'],
            orElse: () => TrainingMode.bodyweight),
        split: SplitType.values.firstWhere((s) => s.name == j['split'],
            orElse: () => SplitType.split3),
        gear: ((j['gear'] as List?) ?? [])
            .map((e) => Equipment.values.firstWhere((v) => v.name == e,
                orElse: () => Equipment.none))
            .toSet(),
        machineIds:
            ((j['machineIds'] as List?) ?? []).map((e) => e as String).toSet(),
        goal: Goal.values.firstWhere((g) => g.name == j['goal'],
            orElse: () => Goal.strength),
        minutesPerSession: (j['minutesPerSession'] ?? 45) as int,
        level: (j['level'] ?? 2) as int,
        age: (j['age'] ?? 30) as int,
        weekdays:
            ((j['weekdays'] as List?) ?? const []).map((e) => e as int).toList(),
        sideSessions: ((j['sideSessions'] as List?) ?? const [])
            .map((e) => SideSession.fromJson(e as Map<String, dynamic>))
            .toList(),
        cyclesPerWeek: (j['cyclesPerWeek'] ?? 1) as int,
      );
}

/// One prescribed exercise inside a scheduled day.
class ScheduleItem {
  final String exerciseId;
  final int sets;

  /// Rep target; 0 when the item is measured in time instead.
  final int reps;

  /// Hold / cardio time target in seconds; 0 when measured in reps.
  final int timeSec;

  /// Reps left in reserve at the end of a set — the ACSM 2026 effort cue.
  /// The stand replaces "train to failure" with "stop 2-3 reps short".
  final int rir;

  /// Rest between sets, in seconds. ACSM 2026 found rest length does NOT
  /// change strength outcomes, so this is a comfort default, not a
  /// prescription, and the UI presents it that way.
  final int restSec;

  const ScheduleItem({
    required this.exerciseId,
    required this.sets,
    this.reps = 0,
    this.timeSec = 0,
    this.rir = 2,
    this.restSec = 90,
  });

  Map<String, dynamic> toJson() => {
        'exerciseId': exerciseId,
        'sets': sets,
        'reps': reps,
        'timeSec': timeSec,
        'rir': rir,
        'restSec': restSec,
      };

  factory ScheduleItem.fromJson(Map<String, dynamic> j) => ScheduleItem(
        exerciseId: j['exerciseId'] as String,
        sets: j['sets'] as int,
        reps: (j['reps'] ?? 0) as int,
        timeSec: (j['timeSec'] ?? 0) as int,
        rir: (j['rir'] ?? 2) as int,
        restSec: (j['restSec'] ?? 90) as int,
      );
}

/// One day of the split cycle.
class ScheduleDay {
  /// 1-based position in the split (day 1 of 3, day 2 of 3, ...).
  final int index;

  /// Suggested weekday (DateTime.monday..sunday).
  final int weekday;

  /// strings key for the day title, e.g. 'dayPush'.
  final String titleKey;

  /// Body parts this day covers.
  final List<BodyPart> parts;

  final List<ScheduleItem> items;

  /// Warm-up minutes (ACSM: 5-10 min before resistance training).
  final int warmupMin;

  /// Aerobic minutes appended to this day, toward the 150 min/week target.
  final int cardioMin;

  const ScheduleDay({
    required this.index,
    required this.weekday,
    required this.titleKey,
    required this.parts,
    required this.items,
    this.warmupMin = 8,
    this.cardioMin = 0,
  });

  Map<String, dynamic> toJson() => {
        'index': index,
        'weekday': weekday,
        'titleKey': titleKey,
        'parts': parts.map((p) => p.name).toList(),
        'items': items.map((i) => i.toJson()).toList(),
        'warmupMin': warmupMin,
        'cardioMin': cardioMin,
      };

  factory ScheduleDay.fromJson(Map<String, dynamic> j) => ScheduleDay(
        index: j['index'] as int,
        weekday: j['weekday'] as int,
        titleKey: j['titleKey'] as String,
        parts: ((j['parts'] as List?) ?? [])
            .map((p) => BodyPart.values.firstWhere((v) => v.name == p,
                orElse: () => BodyPart.core))
            .toList(),
        items: ((j['items'] as List?) ?? [])
            .map((i) => ScheduleItem.fromJson(i as Map<String, dynamic>))
            .toList(),
        warmupMin: (j['warmupMin'] ?? 8) as int,
        cardioMin: (j['cardioMin'] ?? 0) as int,
      );
}

/// A generated weekly schedule.
class TrainingSchedule {
  final DateTime created;
  final ScheduleConfig config;
  final List<ScheduleDay> days;

  /// Weekly aerobic minutes this schedule targets (ACSM: 150 moderate).
  final int weeklyCardioMin;

  List<SideSession> get sideSessions => config.sideSessions;

  SideSession? sideForWeekday(int weekday) {
    for (final s in sideSessions) {
      if (s.weekday == weekday) return s;
    }
    return null;
  }

  const TrainingSchedule({
    required this.created,
    required this.config,
    required this.days,
    required this.weeklyCardioMin,
  });

  ScheduleDay? dayForWeekday(int weekday) {
    for (final d in days) {
      if (d.weekday == weekday) return d;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'created': created.toIso8601String(),
        'config': config.toJson(),
        'days': days.map((d) => d.toJson()).toList(),
        'weeklyCardioMin': weeklyCardioMin,
      };

  factory TrainingSchedule.fromJson(Map<String, dynamic> j) => TrainingSchedule(
        created: DateTime.parse(j['created'] as String),
        config: ScheduleConfig.fromJson(j['config'] as Map<String, dynamic>),
        days: (j['days'] as List)
            .map((d) => ScheduleDay.fromJson(d as Map<String, dynamic>))
            .toList(),
        weeklyCardioMin: (j['weeklyCardioMin'] ?? 150) as int,
      );
}

// ---------------------------------------------------------------------------
// What the user actually did
// ---------------------------------------------------------------------------

/// One set as actually performed, typed in by the user.
class LoggedSet {
  int reps;
  double weightKg;
  int timeSec;
  bool done;

  LoggedSet({
    this.reps = 0,
    this.weightKg = 0,
    this.timeSec = 0,
    this.done = false,
  });

  Map<String, dynamic> toJson() =>
      {'reps': reps, 'weightKg': weightKg, 'timeSec': timeSec, 'done': done};

  factory LoggedSet.fromJson(Map<String, dynamic> j) => LoggedSet(
        reps: (j['reps'] ?? 0) as int,
        weightKg: ((j['weightKg'] ?? 0) as num).toDouble(),
        timeSec: (j['timeSec'] ?? 0) as int,
        done: (j['done'] ?? false) as bool,
      );
}

/// One scheduled exercise plus what the user actually managed.
class LoggedItem {
  final String exerciseId;
  final int plannedSets;
  final int plannedReps;
  final int plannedTimeSec;
  List<LoggedSet> sets;
  String note;

  LoggedItem({
    required this.exerciseId,
    required this.plannedSets,
    required this.plannedReps,
    required this.plannedTimeSec,
    required this.sets,
    this.note = '',
  });

  int get doneSets => sets.where((s) => s.done).length;

  bool get fullyDone => plannedSets > 0 && doneSets >= plannedSets;

  bool get partiallyDone => doneSets > 0 && !fullyDone;

  int get totalReps => sets.where((s) => s.done).fold(0, (a, s) => a + s.reps);

  double get volumeKg => sets
      .where((s) => s.done)
      .fold(0.0, (a, s) => a + s.reps * s.weightKg);

  factory LoggedItem.fromScheduleItem(ScheduleItem it) => LoggedItem(
        exerciseId: it.exerciseId,
        plannedSets: it.sets,
        plannedReps: it.reps,
        plannedTimeSec: it.timeSec,
        sets: List.generate(
          it.sets,
          (_) => LoggedSet(reps: it.reps, timeSec: it.timeSec),
        ),
      );

  Map<String, dynamic> toJson() => {
        'exerciseId': exerciseId,
        'plannedSets': plannedSets,
        'plannedReps': plannedReps,
        'plannedTimeSec': plannedTimeSec,
        'sets': sets.map((s) => s.toJson()).toList(),
        'note': note,
      };

  factory LoggedItem.fromJson(Map<String, dynamic> j) => LoggedItem(
        exerciseId: j['exerciseId'] as String,
        plannedSets: (j['plannedSets'] ?? 0) as int,
        plannedReps: (j['plannedReps'] ?? 0) as int,
        plannedTimeSec: (j['plannedTimeSec'] ?? 0) as int,
        sets: ((j['sets'] as List?) ?? [])
            .map((s) => LoggedSet.fromJson(s as Map<String, dynamic>))
            .toList(),
        note: (j['note'] ?? '') as String,
      );
}

/// Did the user follow the schedule that day?
enum DayStatus { notLogged, done, partial, skipped }

/// The user's own record of one scheduled day.
class PerformanceLog {
  /// yyyy-MM-dd of the day being logged.
  final String dateKey;
  final DateTime date;
  final int dayIndex;
  final String titleKey;
  List<LoggedItem> items;
  String note;

  /// User explicitly marked the day as skipped.
  bool skipped;

  /// Extra aerobic minutes actually done.
  int cardioMin;

  /// Set when the day is a side activity (hiking, a run) rather than a split
  /// session; then [cardioMin] is the whole record.
  final String? sideActivityId;

  /// Minutes the schedule asked for, used for the side-activity adherence.
  final int plannedCardioMin;

  PerformanceLog({
    required this.dateKey,
    required this.date,
    required this.dayIndex,
    required this.titleKey,
    required this.items,
    this.note = '',
    this.skipped = false,
    this.cardioMin = 0,
    this.sideActivityId,
    this.plannedCardioMin = 0,
  });

  static String keyFor(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  factory PerformanceLog.forDay(ScheduleDay day, DateTime date) =>
      PerformanceLog(
        dateKey: keyFor(date),
        date: date,
        dayIndex: day.index,
        titleKey: day.titleKey,
        items: day.items.map(LoggedItem.fromScheduleItem).toList(),
        plannedCardioMin: day.cardioMin,
      );

  factory PerformanceLog.forSide(SideSession session, DateTime date) =>
      PerformanceLog(
        dateKey: keyFor(date),
        date: date,
        dayIndex: 0,
        titleKey: 'sideActivity',
        items: const [],
        sideActivityId: session.activityId,
        plannedCardioMin: session.minutes,
      );

  bool get isSide => sideActivityId != null;

  int get plannedSets => items.fold(0, (a, i) => a + i.plannedSets);

  int get completedSets => items.fold(0, (a, i) => a + i.doneSets);

  /// 0.0 .. 1.0 — how much of the prescribed work actually happened.
  double get adherence {
    if (skipped) return 0;
    if (plannedSets == 0) {
      // a side-activity day is measured in minutes, not sets
      if (plannedCardioMin > 0) {
        return (cardioMin / plannedCardioMin).clamp(0.0, 1.0);
      }
      return 0;
    }
    return (completedSets / plannedSets).clamp(0.0, 1.0);
  }

  double get totalVolumeKg => items.fold(0.0, (a, i) => a + i.volumeKg);

  DayStatus get status {
    if (skipped) return DayStatus.skipped;
    if (plannedSets == 0) {
      if (cardioMin <= 0) return DayStatus.notLogged;
      return cardioMin >= plannedCardioMin ? DayStatus.done : DayStatus.partial;
    }
    if (completedSets == 0) return DayStatus.notLogged;
    return completedSets >= plannedSets ? DayStatus.done : DayStatus.partial;
  }

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'date': date.toIso8601String(),
        'dayIndex': dayIndex,
        'titleKey': titleKey,
        'items': items.map((i) => i.toJson()).toList(),
        'note': note,
        'skipped': skipped,
        'cardioMin': cardioMin,
        'sideActivityId': sideActivityId,
        'plannedCardioMin': plannedCardioMin,
      };

  factory PerformanceLog.fromJson(Map<String, dynamic> j) => PerformanceLog(
        dateKey: j['dateKey'] as String,
        date: DateTime.parse(j['date'] as String),
        dayIndex: (j['dayIndex'] ?? 1) as int,
        titleKey: (j['titleKey'] ?? 'dayFullBody') as String,
        items: ((j['items'] as List?) ?? [])
            .map((i) => LoggedItem.fromJson(i as Map<String, dynamic>))
            .toList(),
        note: (j['note'] ?? '') as String,
        skipped: (j['skipped'] ?? false) as bool,
        cardioMin: (j['cardioMin'] ?? 0) as int,
        sideActivityId: j['sideActivityId'] as String?,
        plannedCardioMin: (j['plannedCardioMin'] ?? 0) as int,
      );
}
