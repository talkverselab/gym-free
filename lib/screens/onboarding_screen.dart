import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/storage.dart';
import '../logic/acsm_scheduler.dart';
import '../models/models.dart';
import '../models/schedule.dart';
import '../widgets/gf_icon.dart';
import '../widgets/plan_pickers.dart';
import 'login_screen.dart';
import 'schedule_common.dart';

/// First run (2026-12 redesign, review 4.4): every question asked once, with
/// nothing pre-selected, and the plan shown before the app opens.
///
/// welcome → where → gear (home gear or gym only) → goal & days → experience
/// → body (optional) → the next three workouts.
class OnboardingScreen extends StatefulWidget {
  final VoidCallback onDone;

  /// Set on first run: the last button starts the first workout instead of
  /// just opening the app.
  final VoidCallback? onStartFirst;

  const OnboardingScreen({super.key, required this.onDone, this.onStartFirst});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

enum _Q { where, gear, goalDays, experience, body }

class _OnboardingScreenState extends State<OnboardingScreen> {
  /// -1 = welcome, 0.. = index into [_questions], [_questions.length] = ready
  int _step = -1;

  TrainWhere? _where;
  Set<Equipment> _gear = {};
  Set<String> _machines = MachinePicker.common;
  Goal? _goal;
  int? _days;
  int? _experience; // 1..3
  String? _sex; // 'm' | 'f' | 'n'
  final _age = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  bool _making = false;

  TrainingSchedule? _ready;

  List<_Q> get _questions => [
    _Q.where,
    if (_where != null && _where != TrainWhere.bodyweight) _Q.gear,
    _Q.goalDays,
    _Q.experience,
    _Q.body,
  ];

  bool get _welcome => _step < 0;
  bool get _done => _step >= _questions.length;
  _Q? get _q => _welcome || _done ? null : _questions[_step];

  @override
  void dispose() {
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  /// Whether the question on screen has an answer. Nothing is pre-picked,
  /// so "next" stays off until the user chooses (review 3.1).
  bool get _answered => switch (_q) {
    _Q.where => _where != null,
    _Q.gear =>
      _where == TrainWhere.gym ? _machines.isNotEmpty : _gear.isNotEmpty,
    _Q.goalDays => _goal != null && _days != null,
    _Q.experience => _experience != null,
    _Q.body => true,
    null => true,
  };

  void _go(int step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
  }

  void _next() {
    if (_welcome) return _go(0);
    if (_done) {
      final start = widget.onStartFirst;
      return start != null ? start() : widget.onDone();
    }
    if (_step == _questions.length - 1) {
      _finish();
    } else {
      _go(_step + 1);
    }
  }

  void _back() => _go(_step - 1);

  /// Three plain answers stand in for the old self-test: they set both how
  /// long the user has trained and a starting capacity.
  static const _expAnswers = {
    1: (months: 0, pushups: 3, squats: 10),
    2: (months: 6, pushups: 10, squats: 20),
    3: (months: 24, pushups: 25, squats: 40),
  };

  /// A typed number, or 0 for "not given" when blank or out of range.
  static int _num(TextEditingController c, int min, int max) {
    final v = int.tryParse(c.text.trim()) ?? 0;
    return v >= min && v <= max ? v : 0;
  }

  Future<void> _finish() async {
    if (_making) return;
    setState(() => _making = true);
    final where = _where ?? TrainWhere.bodyweight;
    final exp = _expAnswers[_experience ?? 1]!;
    final profile = UserProfile(
      heightCm: _num(_height, 100, 230).toDouble(),
      weightKg: _num(_weight, 25, 250).toDouble(),
      age: _num(_age, 10, 100),
      sex: _sex ?? 'n',
      goal: _goal ?? Goal.habit,
      daysPerWeek: _days ?? 3,
      minutesPerSession: 30,
      equipment: switch (where) {
        TrainWhere.bodyweight => <Equipment>{},
        TrainWhere.homeGear => {..._gear},
        TrainWhere.gym => {Equipment.machine},
      },
      maxPushups: exp.pushups,
      maxSquats: exp.squats,
      monthsTrained: exp.months,
    );
    await Storage.saveProfile(profile);
    // a first schedule straight from the answers, so Today has a workout the
    // moment onboarding ends; plan settings show the same answers later
    final cfg = ScheduleConfig(
      mode: where.mode,
      modes: {where.mode},
      split: recommendedSplit(profile.experienceLevel).split,
      gear: where == TrainWhere.homeGear ? {..._gear} : const {},
      machineIds: where == TrainWhere.gym ? {..._machines} : const {},
      goal: profile.goal,
      minutesPerSession: profile.minutesPerSession,
      level: profile.capacityLevel,
      experienceLevel: profile.experienceLevel,
      returning: profile.isReturning,
      age: profile.age == 0 ? 30 : profile.age,
    );
    final schedule = AcsmScheduler.generate(cfg);
    await Storage.saveSchedule(schedule, reason: 'onboarding');
    if (!mounted) return;
    setState(() {
      _ready = schedule;
      _making = false;
    });
    _go(_questions.length);
  }

  Future<void> _restoreFromAccount() async {
    final ok = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const LoginScreen()));
    if (ok != true || !mounted) return;
    final restored = await Storage.loadProfile() != null;
    if (!mounted) return;
    if (restored) {
      widget.onDone();
    } else {
      // signed in, but the account has no profile yet: carry on setting up
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.t('obNoRemoteProfile'))));
      _go(0);
    }
  }

  void _toggleLang() {
    final next = S.isKo ? 'en' : 'ko';
    S.lang.value = next;
    Storage.saveLang(next);
    setState(() {});
  }

  void _skipBody() {
    _age.clear();
    _height.clear();
    _weight.clear();
    _sex = null;
    _finish();
  }

  // ------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final asking = _q != null;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Row(
                children: [
                  if (asking)
                    IconButton(
                      tooltip: S.t('back'),
                      icon: const Icon(Icons.arrow_back),
                      onPressed: _back,
                    )
                  else
                    const SizedBox(width: 48),
                  Expanded(child: asking ? _dots() : const SizedBox()),
                  if (_welcome)
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: GfColors.textDim,
                      ),
                      icon: const Icon(Icons.translate, size: 18),
                      label: Text(S.isKo ? 'English' : '한국어'),
                      onPressed: _toggleLang,
                    )
                  else if (_q == _Q.body)
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: GfColors.textDim,
                      ),
                      onPressed: _making ? null : _skipBody,
                      child: Text(S.t('obSkip')),
                    )
                  else
                    const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: KeyedSubtree(
                  key: ValueKey(_q ?? (_welcome ? 'welcome' : 'ready')),
                  child: switch (_q) {
                    _Q.where => _whereStep(),
                    _Q.gear => _gearStep(),
                    _Q.goalDays => _goalDaysStep(),
                    _Q.experience => _experienceStep(),
                    _Q.body => _bodyStep(),
                    null => _welcome ? _welcomeStep() : _readyStep(),
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: _answered && !_making ? _next : null,
                  child: Text(_buttonLabel),
                ),
              ),
            ),
            if (_welcome)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: GfColors.textDim),
                onPressed: _restoreFromAccount,
                child: Text(S.t('obHaveAccount')),
              ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  String get _buttonLabel {
    if (_welcome) return S.t('obStart');
    if (_done) {
      return S.t(widget.onStartFirst != null ? 'obReadyStart' : 'obReadyGo');
    }
    return _step == _questions.length - 1 ? S.t('obFinish') : S.t('next');
  }

  /// One dot per question actually asked (gear only appears for home gear
  /// or the gym), so the count never promises screens that do not come.
  Widget _dots() => Semantics(
    label: '${_step + 1} / ${_questions.length}',
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < _questions.length; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: i == _step ? 22 : 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: i <= _step ? GfColors.action : GfColors.surfaceHi,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    ),
  );

  // ------------------------------------------------------------ pieces

  Widget _pad(List<Widget> children) => ListView(
    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
    children: children,
  );

  Widget _title(String s, {String? sub}) => Padding(
    padding: const EdgeInsets.only(bottom: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s, style: GfType.title1.copyWith(fontSize: 28, height: 1.3)),
        if (sub != null) ...[
          const SizedBox(height: 8),
          Text(sub, style: GfType.body.copyWith(color: GfColors.textDim)),
        ],
      ],
    ),
  );

  Widget _label(String s) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(s, style: GfType.title2),
  );

  /// A big answer that shows a check when picked.
  Widget _option(
    String label,
    bool on,
    VoidCallback onTap, {
    IconData? icon,
    GfIcon? gfIcon,
    String? sub,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: on ? GfColors.action : GfColors.surface,
      borderRadius: BorderRadius.circular(GfRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(GfRadius.md),
        onTap: () => setState(onTap),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: on ? GfColors.onAction : GfColors.textDim),
                const SizedBox(width: 14),
              ],
              if (gfIcon != null) ...[
                GfIconView(
                  gfIcon,
                  color: on ? GfColors.onAction : GfColors.textDim,
                ),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: GfType.title2.copyWith(
                        fontWeight: FontWeight.w700,
                        color: on ? GfColors.onAction : GfColors.text,
                      ),
                    ),
                    if (sub != null)
                      Text(
                        sub,
                        style: GfType.label.copyWith(
                          color: on ? GfColors.onAction : GfColors.textDim,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                on ? Icons.check_circle : Icons.circle_outlined,
                color: on ? GfColors.onAction : GfColors.surfaceHi,
              ),
            ],
          ),
        ),
      ),
    ),
  );

  /// Equal-width answers on one line (days a week, sex).
  Widget _row<T>(
    List<T> options,
    T? selected,
    String Function(T) label,
    ValueChanged<T> onPick,
  ) => Row(
    children: [
      for (var i = 0; i < options.length; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(
          child: Material(
            color: options[i] == selected ? GfColors.action : GfColors.surface,
            borderRadius: BorderRadius.circular(GfRadius.md),
            child: InkWell(
              borderRadius: BorderRadius.circular(GfRadius.md),
              onTap: () => setState(() => onPick(options[i])),
              child: SizedBox(
                height: 52,
                child: Center(
                  child: Text(
                    label(options[i]),
                    maxLines: 1,
                    style: GfType.body.copyWith(
                      fontWeight: FontWeight.w700,
                      color: options[i] == selected
                          ? GfColors.onAction
                          : GfColors.text,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ],
  );

  Widget _numberField(TextEditingController c, String label, String unit) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(3),
          ],
          style: GfType.title2,
          decoration: InputDecoration(labelText: label, suffixText: unit),
        ),
      );

  // ------------------------------------------------------------- steps

  Widget _welcomeStep() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 28),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset('assets/icon/icon_fg.png', width: 132, height: 132),
        const SizedBox(height: 8),
        Text(
          S.t('appName'),
          style: GfType.title1.copyWith(color: GfColors.action),
        ),
        const SizedBox(height: 18),
        Text(
          S.t('obPromise'),
          textAlign: TextAlign.center,
          style: GfType.title2.copyWith(height: 1.5),
        ),
      ],
    ),
  );

  Widget _whereStep() => _pad([
    _title(S.t('obQWhere')),
    for (final w in TrainWhere.values)
      _option(w.label, _where == w, () => _where = w, gfIcon: w.icon, sub: w.sub),
  ]);

  Widget _gearStep() => _where == TrainWhere.gym
      ? _pad([
          _title(S.t('obQGym'), sub: S.t('obQGymSub')),
          MachinePicker(
            selected: _machines,
            onChanged: (v) => setState(() => _machines = v),
          ),
        ])
      : _pad([
          _title(S.t('obQGear'), sub: S.t('obQGearSub')),
          GearPicker(
            selected: _gear,
            onChanged: (v) => setState(() => _gear = v),
          ),
        ]);

  static String _goalKey(Goal g) => switch (g) {
    Goal.strength => 'goalStrength',
    Goal.weightLoss => 'goalWeightLoss',
    Goal.endurance => 'goalEndurance',
    Goal.habit => 'goalHabit',
  };

  static IconData _goalIcon(Goal g) => switch (g) {
    Goal.strength => Icons.fitness_center,
    Goal.weightLoss => Icons.local_fire_department_outlined,
    Goal.endurance => Icons.directions_run,
    Goal.habit => Icons.event_repeat,
  };

  Widget _goalDaysStep() => _pad([
    _title(S.t('obQGoalDays')),
    _label(S.t('obGoalLabel')),
    for (final g in Goal.values)
      _option(
        S.t(_goalKey(g)),
        _goal == g,
        () => _goal = g,
        icon: _goalIcon(g),
      ),
    const SizedBox(height: 18),
    _label(S.t('obDaysLabel')),
    _row<int>(
      const [2, 3, 4, 5, 6],
      _days,
      (v) => S.t('obDaysN').replaceFirst('{n}', '$v'),
      (v) => _days = v,
    ),
  ]);

  Widget _experienceStep() => _pad([
    _title(S.t('obQExp')),
    for (final e in const [1, 2, 3])
      _option(
        S.t('obExp$e'),
        _experience == e,
        () => _experience = e,
        sub: S.t('obExp${e}Sub'),
      ),
  ]);

  Widget _bodyStep() => _pad([
    _title(S.t('obQBody'), sub: S.t('obBodyWhy')),
    _label(S.t('obSex')),
    _row<String>(
      const ['m', 'f', 'n'],
      _sex,
      (v) => S.t(switch (v) {
        'm' => 'obMale',
        'f' => 'obFemale',
        _ => 'obSexNone',
      }),
      (v) => _sex = v,
    ),
    const SizedBox(height: 20),
    _numberField(_age, S.t('obAge'), S.t('obYears')),
    _numberField(_height, S.t('obHeightLabel'), S.t('obCm')),
    _numberField(_weight, S.t('obWeightLabel'), S.t('obKg')),
  ]);

  static const _nextKeys = ['planNext1', 'planNext2', 'planNext3'];

  /// The answer to all the questions: the same next-three cards as the plan
  /// tab, drawn from the schedule just saved.
  Widget _readyStep() {
    final s = _ready;
    if (s == null || s.days.isEmpty) return const SizedBox.shrink();
    final ko = S.isKo;
    final n = s.days.length < 3 ? s.days.length : 3;
    return _pad([
      const SizedBox(height: 4),
      const Icon(Icons.check_circle, color: GfColors.action, size: 48),
      const SizedBox(height: 12),
      _title(S.t('obReadyTitle'), sub: S.t('obReadySub')),
      for (var k = 0; k < n; k++) _readyCard(s, k, ko),
    ]);
  }

  Widget _readyCard(TrainingSchedule s, int k, bool ko) {
    final slot = s.wrap(s.nextIndex + k);
    final day = s.days[slot];
    final names = [
      for (final it in day.items)
        exerciseByIdOrNull(it.exerciseId)?.name(ko) ?? it.exerciseId,
    ];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GfColors.surface,
        borderRadius: BorderRadius.circular(GfRadius.md),
        border: k == 0 ? Border.all(color: GfColors.action, width: 1.5) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                S.t(_nextKeys[k]),
                style: GfType.caption.copyWith(
                  color: k == 0 ? GfColors.action : GfColors.textDim,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                S
                    .t('planCardMeta')
                    .replaceFirst('{n}', '${day.items.length}')
                    .replaceFirst('{m}', '${estimateMinutes(day)}'),
                style: GfType.caption.copyWith(color: GfColors.textDim),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(dayName(s, slot), style: GfType.title2),
          const SizedBox(height: 4),
          Text(
            names.join(' · '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GfType.label.copyWith(color: GfColors.textDim),
          ),
        ],
      ),
    );
  }
}
