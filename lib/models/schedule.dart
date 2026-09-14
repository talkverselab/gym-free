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

  /// Set for a one-off: "today is a run" picked from the swap sheet. Such an
  /// entry applies to that date only, never to the weekday in general.
  final String? dateKey;

  const SideSession({
    required this.activityId,
    required this.weekday,
    required this.minutes,
    this.dateKey,
  });

  bool get isOneOff => dateKey != null;

  SideSession copyWith({String? activityId, int? weekday, int? minutes}) =>
      SideSession(
        activityId: activityId ?? this.activityId,
        weekday: weekday ?? this.weekday,
        minutes: minutes ?? this.minutes,
        dateKey: dateKey,
      );

  Map<String, dynamic> toJson() => {
        'activityId': activityId,
        'weekday': weekday,
        'minutes': minutes,
        if (dateKey != null) 'dateKey': dateKey,
      };

  factory SideSession.fromJson(Map<String, dynamic> j) => SideSession(
        activityId: j['activityId'] as String,
        weekday: (j['weekday'] ?? DateTime.saturday) as int,
        minutes: (j['minutes'] ?? 60) as int,
        dateKey: j['dateKey'] as String?,
      );
}

/// The user's answers in the schedule setup wizard.
class ScheduleConfig {
  /// The primary track — kept for older saves and for labels; the plan is
  /// actually drawn from every track in [modes].
  final TrainingMode mode;

  /// Every track the user picked. More than one means the sessions mix
  /// them: a gym day still has bodyweight and band work in it, a home day
  /// can borrow a machine when the user said they have one.
  final Set<TrainingMode> modes;
  final SplitType split;

  /// Home gear owned, used when [modes] has [TrainingMode.bodyweightGear].
  final Set<Equipment> gear;

  /// Machine ids available at the gym, used when [mode] is
  /// [TrainingMode.machine].
  final Set<String> machineIds;

  final Goal goal;
  final int minutesPerSession;

  /// What the body can do today — decides sets and reps.
  final int level;

  /// How long the user has trained, decayed by any layoff — caps how hard an
  /// exercise may be.
  final int experienceLevel;

  /// Back after a long break: the same exercises, one set fewer for a while.
  final bool returning;

  /// Older adults are steered away from training to failure.
  final int age;

  /// Hiking, climbing, dance and the like. These are the one thing pinned to
  /// a weekday — they are fixed points in the user's week (hiking on Sunday),
  /// while the split itself just follows the days actually trained.
  final List<SideSession> sideSessions;

  const ScheduleConfig({
    required this.mode,
    required this.split,
    required this.goal,
    required this.minutesPerSession,
    required this.level,
    int? experienceLevel,
    this.returning = false,
    this.age = 30,
    this.gear = const {},
    this.machineIds = const {},
    this.sideSessions = const [],
    Set<TrainingMode>? modes,
  })  : experienceLevel = experienceLevel ?? level,
        modes = modes ?? const {};

  /// [modes], never empty: an old save without the field means "the one
  /// track in [mode]".
  Set<TrainingMode> get tracks => modes.isEmpty ? {mode} : modes;

  bool has(TrainingMode m) => tracks.contains(m);

  /// The plan is six training days out of any seven, with the seventh left
  /// for something else. There is no fixed week start: the seven days are
  /// always the last seven, counted from whenever the user trained.
  static const sessionsPerWeek = 6;

  /// Sessions per muscle group per week. The split rotates through the six
  /// training days; a 3-way split hits every part 6/3 = 2 times. The 4- and
  /// 5-way splits would fall short (1.5 / 1.2), so their templates give every
  /// part a second appearance as a *secondary* part on another day (one
  /// exercise there) — see AcsmScheduler.template — which brings them to
  /// 2 × 6/4 = 3.0 and 2 × 6/5 = 2.4. ACSM 2026 asks for 2+.
  double get weeklyFrequency => switch (split) {
        SplitType.split3 => 2.0,
        SplitType.split4 => 3.0,
        SplitType.split5 => 2.4,
      };

  /// ACSM 2026: every major muscle group 2+ times a week.
  bool get meetsAcsmFrequency => weeklyFrequency >= 2;

  ScheduleConfig copyWith({
    TrainingMode? mode,
    SplitType? split,
    Set<Equipment>? gear,
    Set<String>? machineIds,
    Goal? goal,
    int? minutesPerSession,
    int? level,
    int? experienceLevel,
    bool? returning,
    int? age,
    List<SideSession>? sideSessions,
    Set<TrainingMode>? modes,
  }) =>
      ScheduleConfig(
        mode: mode ?? this.mode,
        modes: modes ?? this.modes,
        split: split ?? this.split,
        gear: gear ?? this.gear,
        machineIds: machineIds ?? this.machineIds,
        goal: goal ?? this.goal,
        minutesPerSession: minutesPerSession ?? this.minutesPerSession,
        level: level ?? this.level,
        experienceLevel: experienceLevel ?? this.experienceLevel,
        returning: returning ?? this.returning,
        age: age ?? this.age,
        sideSessions: sideSessions ?? this.sideSessions,
      );

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'modes': tracks.map((m) => m.name).toList(),
        'split': split.name,
        'gear': gear.map((e) => e.name).toList(),
        'machineIds': machineIds.toList(),
        'goal': goal.name,
        'minutesPerSession': minutesPerSession,
        'level': level,
        'experienceLevel': experienceLevel,
        'returning': returning,
        'age': age,
        'sideSessions': sideSessions.map((e) => e.toJson()).toList(),
      };

  factory ScheduleConfig.fromJson(Map<String, dynamic> j) => ScheduleConfig(
        mode: TrainingMode.values.firstWhere((m) => m.name == j['mode'],
            orElse: () => TrainingMode.bodyweight),
        modes: {
          for (final name in (j['modes'] as List?) ?? const [])
            for (final m in TrainingMode.values)
              if (m.name == name) m,
        },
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
        experienceLevel: j['experienceLevel'] as int?,
        returning: (j['returning'] ?? false) as bool,
        age: (j['age'] ?? 30) as int,
        sideSessions: ((j['sideSessions'] as List?) ?? const [])
            .map((e) => SideSession.fromJson(e as Map<String, dynamic>))
            .toList(),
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

  ScheduleDay copyWith({List<ScheduleItem>? items}) => ScheduleDay(
        index: index,
        weekday: weekday,
        titleKey: titleKey,
        parts: parts,
        items: items ?? this.items,
        warmupMin: warmupMin,
        cardioMin: cardioMin,
      );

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

/// yyyy-MM-dd, the key used for per-day records.
String dateKeyOf(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// One exercise carried over from a day that was missed or cut short. It
/// waits in the schedule and rides along with the next session that trains
/// the same body part.
class MakeupItem {
  /// The day it was missed on.
  final String fromDateKey;

  final ScheduleItem item;
  final BodyPart part;

  const MakeupItem({
    required this.fromDateKey,
    required this.item,
    required this.part,
  });

  Map<String, dynamic> toJson() => {
        'fromDateKey': fromDateKey,
        'item': item.toJson(),
        'part': part.name,
      };

  factory MakeupItem.fromJson(Map<String, dynamic> j) => MakeupItem(
        fromDateKey: j['fromDateKey'] as String,
        item: ScheduleItem.fromJson(j['item'] as Map<String, dynamic>),
        part: BodyPart.values.firstWhere((v) => v.name == j['part'],
            orElse: () => BodyPart.core),
      );
}

/// A training schedule driven by the days the user actually trains.
///
/// There are no weekdays and no week start. [days] is a rotation — push A,
/// pull A, legs A, push B, ... — and [nextIndex] points at the session that
/// comes next. It only moves when the user does something:
///
/// * trains → the rotation moves on to the next session;
/// * marks the day skipped → it moves on too, and one exercise per body part
///   of the skipped session is carried to the next day that trains that part;
/// * does nothing at all → nothing moves; the same session is waiting next
///   time, so a missed day never silently throws the plan away;
/// * swaps today's session → [nextIndex] jumps there, and every later session
///   follows on from it.
class TrainingSchedule {
  final DateTime created;
  final ScheduleConfig config;

  /// The rotation, in order.
  final List<ScheduleDay> days;

  /// Weekly aerobic minutes this schedule targets (ACSM: 150 moderate).
  final int weeklyCardioMin;

  /// Rotation slot of the session to do next.
  final int nextIndex;

  /// Exercises carried over, waiting for a session that trains their part.
  final List<MakeupItem> makeups;

  const TrainingSchedule({
    required this.created,
    required this.config,
    required this.days,
    required this.weeklyCardioMin,
    this.nextIndex = 0,
    this.makeups = const [],
  });

  List<SideSession> get sideSessions => config.sideSessions;

  int wrap(int i) =>
      days.isEmpty ? 0 : ((i % days.length) + days.length) % days.length;

  /// The session [offset] steps after the next one (0 = the next one).
  ScheduleDay sessionAt(int offset) => days[wrap(nextIndex + offset)];

  ScheduleDay get nextSession => sessionAt(0);

  /// Carried-over exercises that ride along with [day]: at most one per body
  /// part, and only for parts the day actually trains. If the day already has
  /// that exercise, it still rides along as extra sets — skipping it instead
  /// would leave the carry-over waiting forever when both variants of a split
  /// day share their exercises (a small bodyweight pool does exactly that).
  List<MakeupItem> makeupsFor(ScheduleDay day) {
    final seen = <BodyPart>{};
    final out = <MakeupItem>[];
    for (final m in makeups) {
      if (!day.parts.contains(m.part) || seen.contains(m.part)) continue;
      seen.add(m.part);
      out.add(m);
    }
    return out;
  }

  /// A side activity pinned to [date]: a one-off for that exact date wins,
  /// then anything set for its weekday.
  SideSession? sideFor(DateTime date) {
    final key = dateKeyOf(date);
    for (final s in sideSessions) {
      if (s.dateKey == key) return s;
    }
    for (final s in sideSessions) {
      if (!s.isOneOff && s.weekday == date.weekday) return s;
    }
    return null;
  }

  /// Make [date] a one-off side day (a run, a hike…) instead of the next
  /// strength session; the rotation simply resumes the day after. Replaces
  /// any earlier one-off for the same date and drops stale ones.
  TrainingSchedule withSideOn(DateTime date, SideSession side) {
    final key = dateKeyOf(date);
    final today = dateOnly(DateTime.now());
    final kept = [
      for (final s in sideSessions)
        if (!s.isOneOff ||
            (s.dateKey != key &&
                !DateTime.parse(s.dateKey!).isBefore(today)))
          s,
    ];
    return copyWith(
        config: config.copyWith(sideSessions: [
      ...kept,
      SideSession(
          activityId: side.activityId,
          weekday: date.weekday,
          minutes: side.minutes,
          dateKey: key),
    ]));
  }

  /// Undo [withSideOn] for [date].
  TrainingSchedule withoutSideOn(DateTime date) {
    final key = dateKeyOf(date);
    return copyWith(
        config: config.copyWith(
            sideSessions: [
          for (final s in sideSessions)
            if (s.dateKey != key) s,
        ]));
  }

  /// Do slot [index] today instead; everything after follows on from it.
  TrainingSchedule swappedTo(int index) => copyWith(nextIndex: wrap(index));

  /// Replace a whole session's exercise list — reordering, mostly.
  TrainingSchedule withItems(int slot, List<ScheduleItem> items) {
    final next = [...days];
    next[wrap(slot)] = days[wrap(slot)].copyWith(items: items);
    return copyWith(days: next);
  }

  /// Replace one exercise in one session of the rotation.
  TrainingSchedule withItem(int slot, int itemIndex, ScheduleItem item) {
    final day = days[wrap(slot)];
    final items = [...day.items];
    items[itemIndex] = item;
    final next = [...days];
    next[wrap(slot)] = day.copyWith(items: items);
    return copyWith(days: next);
  }

  TrainingSchedule copyWith({
    int? nextIndex,
    List<MakeupItem>? makeups,
    List<ScheduleDay>? days,
    ScheduleConfig? config,
  }) =>
      TrainingSchedule(
        created: created,
        config: config ?? this.config,
        days: days ?? this.days,
        weeklyCardioMin: weeklyCardioMin,
        nextIndex: nextIndex ?? this.nextIndex,
        makeups: makeups ?? this.makeups,
      );

  Map<String, dynamic> toJson() => {
        'created': created.toIso8601String(),
        'config': config.toJson(),
        'days': days.map((d) => d.toJson()).toList(),
        'weeklyCardioMin': weeklyCardioMin,
        'nextIndex': nextIndex,
        'makeups': makeups.map((m) => m.toJson()).toList(),
      };

  factory TrainingSchedule.fromJson(Map<String, dynamic> j) => TrainingSchedule(
        created: DateTime.parse(j['created'] as String),
        config: ScheduleConfig.fromJson(j['config'] as Map<String, dynamic>),
        days: (j['days'] as List)
            .map((d) => ScheduleDay.fromJson(d as Map<String, dynamic>))
            .toList(),
        weeklyCardioMin: (j['weeklyCardioMin'] ?? 150) as int,
        nextIndex: (j['nextIndex'] ?? 0) as int,
        makeups: ((j['makeups'] as List?) ?? const [])
            .map((m) => MakeupItem.fromJson(m as Map<String, dynamic>))
            .toList(),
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

  static String keyFor(DateTime d) => dateKeyOf(d);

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

// ---------------------------------------------------------------------------
// Which exercises the user actually wants
// ---------------------------------------------------------------------------

/// A running score per exercise: swapping one out counts against it, picking
/// one counts for it. The scheduler ranks candidates by this first, so an
/// exercise the user keeps rejecting sinks to the bottom of every list — and
/// one they keep choosing floats up. Nothing is ever removed outright: a
/// rejected exercise is still offered, just last.
class ExercisePrefs {
  final Map<String, int> score;

  const ExercisePrefs([this.score = const {}]);

  int of(String exerciseId) => score[exerciseId] ?? 0;

  bool isRejected(String exerciseId) => of(exerciseId) < 0;

  ExercisePrefs bump(String exerciseId, int delta) =>
      ExercisePrefs({...score, exerciseId: of(exerciseId) + delta});

  /// The user swapped [from] out for [to].
  ExercisePrefs swapped({required String from, required String to}) =>
      bump(from, -1).bump(to, 1);

  Map<String, dynamic> toJson() => {'score': score};

  factory ExercisePrefs.fromJson(Map<String, dynamic> j) => ExercisePrefs({
        for (final e in ((j['score'] as Map?) ?? const {}).entries)
          e.key as String: (e.value as num).toInt(),
      });
}
