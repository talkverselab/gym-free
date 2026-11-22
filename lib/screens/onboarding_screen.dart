import 'package:flutter/material.dart';

import '../core/adaptive.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/storage.dart';
import '../logic/acsm_scheduler.dart';
import '../models/models.dart';
import '../models/schedule.dart';
import 'login_screen.dart';

/// First run (2026-11-22 rebuild): one question per screen, answered by
/// tapping or sliding — no keyboard — and the plan shown before the app opens.
///
/// welcome → goal → days & minutes → gear → body → experience → how many
/// in one go → "your plan is ready".
class OnboardingScreen extends StatefulWidget {
  final VoidCallback onDone;
  const OnboardingScreen({super.key, required this.onDone});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _page = PageController();
  int _step = 0;

  double _height = 170;
  double _weight = 70;
  int _age = 30;
  DateTime? _birthDate;
  String _sex = 'm';
  Goal _goal = Goal.strength;
  int _daysPerWeek = 3;
  int _minutes = 30;
  final Set<Equipment> _equipment = {};
  int _maxPushups = 10;
  int _maxSquats = 20;
  int _monthsTrained = 0;
  int _layoffWeeks = 0;

  TrainingSchedule? _ready; // set once the plan has been made

  static const _questions = 6; // steps 1..6; 0 is the welcome, 7 the result
  static const _last = 7;

  void _go(int step) => _page.animateToPage(step,
      duration: const Duration(milliseconds: 260), curve: Curves.easeOut);

  void _next() => _step == _questions ? _finish() : _go(_step + 1);

  Future<void> _finish() async {
    final profile = UserProfile(
      heightCm: _height,
      weightKg: _weight,
      age: _age,
      birthDate: _birthDate,
      sex: _sex,
      goal: _goal,
      daysPerWeek: _daysPerWeek,
      minutesPerSession: _minutes,
      equipment: _equipment,
      maxPushups: _maxPushups,
      maxSquats: _maxSquats,
      monthsTrained: _monthsTrained,
      layoffWeeks: _monthsTrained == 0 ? 0 : _layoffWeeks,
    );
    await Storage.saveProfile(profile);
    // a first schedule straight from the answers, so Today has a workout the
    // moment onboarding ends; the plan screen can refine it later
    final gear = {..._equipment}..remove(Equipment.none);
    final cfg = ScheduleConfig(
      mode: gear.isEmpty ? TrainingMode.bodyweight : TrainingMode.bodyweightGear,
      split: SplitType.split3,
      gear: gear,
      goal: profile.goal,
      minutesPerSession: profile.minutesPerSession,
      level: profile.capacityLevel,
      experienceLevel: profile.experienceLevel,
      returning: profile.isReturning,
      age: profile.age,
    );
    final schedule = AcsmScheduler.generate(cfg);
    await Storage.saveSchedule(schedule, reason: 'onboarding');
    if (!mounted) return;
    setState(() => _ready = schedule);
    _go(_last);
  }

  Future<void> _restoreFromAccount() async {
    final ok = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const LoginScreen()));
    if (ok != true || !mounted) return;
    final restored = await Storage.loadProfile() != null;
    if (!mounted) return;
    if (restored) {
      widget.onDone();
    } else {
      // signed in, but the account has no profile yet: carry on setting up
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.t('obNoRemoteProfile'))));
      _go(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final asking = _step >= 1 && _step <= _questions;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // back + progress, only while questions are being asked
            SizedBox(
              height: 52,
              child: asking
                  ? Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => _go(_step - 1),
                        ),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: _step / _questions,
                              minHeight: 5,
                              backgroundColor: GfColors.surfaceHi,
                              color: GfColors.neon,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 64,
                          child: Text('$_step / $_questions',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: GfColors.textDim,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ],
                    )
                  : null,
            ),
            Expanded(
              child: PageView(
                controller: _page,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _step = i),
                children: [
                  _welcome(),
                  _goalStep(),
                  _rhythmStep(),
                  _gearStep(),
                  _bodyStep(),
                  _experienceStep(),
                  _testStep(),
                  _readyStep(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    textStyle: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                  onPressed: _step == 0
                      ? () => _go(1)
                      : _step == _last
                          ? widget.onDone
                          : _next,
                  child: Text(_step == 0
                      ? S.t('obStart')
                      : _step == _last
                          ? S.t('obReadyGo')
                          : _step == _questions
                              ? S.t('obFinish')
                              : S.t('next')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------ pieces

  Widget _pad(List<Widget> children) => ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        children: children,
      );

  Widget _q(String s, {String? sub}) => Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s,
                style: const TextStyle(
                    fontSize: 32,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5)),
            if (sub != null) ...[
              const SizedBox(height: 10),
              Text(sub,
                  style: const TextStyle(
                      color: GfColors.textDim, fontSize: 14, height: 1.5)),
            ],
          ],
        ),
      );

  /// A big tappable answer.
  Widget _option(String label, bool on, VoidCallback onTap,
          {IconData? icon}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: on ? GfColors.neon : GfColors.surface,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: on ? Colors.black : GfColors.textDim),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: Text(label,
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: on ? Colors.black : GfColors.text)),
                  ),
                  if (on) const Icon(Icons.check, color: Colors.black),
                ],
              ),
            ),
          ),
        ),
      );

  /// A row of equal pills for a small set of numbers.
  Widget _pills<T>(List<T> options, T selected, String Function(T) label,
          ValueChanged<T> onPick) =>
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final o in options)
            Material(
              color: o == selected ? GfColors.neon : GfColors.surface,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() => onPick(o)),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  child: Text(label(o),
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: o == selected ? Colors.black : GfColors.text)),
                ),
              ),
            ),
        ],
      );

  /// A number picked by sliding: label on the left, big value on the right.
  Widget _slide(String label, double value, double min, double max, String unit,
          ValueChanged<double> onChanged) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(label,
                      style: const TextStyle(
                          color: GfColors.textDim,
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                ),
                Text('${value.round()}',
                    style: const TextStyle(
                        fontSize: 30, fontWeight: FontWeight.w900)),
                const SizedBox(width: 4),
                Text(unit,
                    style: const TextStyle(
                        color: GfColors.textDim, fontWeight: FontWeight.w700)),
              ],
            ),
            Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: (max - min).round(),
              activeColor: GfColors.neon,
              inactiveColor: GfColors.surfaceHi,
              onChanged: (v) => setState(() => onChanged(v)),
            ),
          ],
        ),
      );

  // ------------------------------------------------------------- steps

  Widget _welcome() => _pad([
        const SizedBox(height: 8),
        Image.asset('assets/icon/icon_fg.png', width: 120, height: 120,
            alignment: Alignment.centerLeft),
        const SizedBox(height: 12),
        Text(S.t('obWelcomeTitle'),
            style: const TextStyle(
                fontSize: 34,
                height: 1.15,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5)),
        const SizedBox(height: 24),
        for (final (icon, key) in [
          (Icons.videocam_outlined, 'obP1'),
          (Icons.visibility_off_outlined, 'obP2'),
          (Icons.auto_awesome_outlined, 'obP3'),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Icon(icon, color: GfColors.neon),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(S.t(key),
                      style: const TextStyle(fontSize: 15, height: 1.4)),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: _pills<String>(const ['ko', 'en'], S.lang.value,
              (v) => v == 'ko' ? '한국어' : 'English', (v) {
            S.lang.value = v;
            Storage.saveLang(v);
          }),
        ),
        const SizedBox(height: 16),
        // After a reinstall the records live on the server: sign in here and
        // they come straight back, no need to answer again.
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            style: TextButton.styleFrom(
                foregroundColor: GfColors.textDim, padding: EdgeInsets.zero),
            icon: const Icon(Icons.cloud_download_outlined, size: 18),
            label: Text(S.t('obHaveAccount')),
            onPressed: _restoreFromAccount,
          ),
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

  /// One tap answers and moves on.
  Widget _goalStep() => _pad([
        _q(S.t('obQGoal')),
        for (final g in Goal.values)
          _option(S.t(_goalKey(g)), _goal == g, () {
            setState(() => _goal = g);
            _go(2);
          }, icon: _goalIcon(g)),
      ]);

  Widget _rhythmStep() => _pad([
        _q(S.t('obQDays')),
        _pills<int>(const [2, 3, 4, 5, 6], _daysPerWeek, (v) => '$v',
            (v) => _daysPerWeek = v),
        const SizedBox(height: 32),
        Text(S.t('obQMin'),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        _pills<int>(const [20, 30, 45, 60, 90], _minutes,
            (v) => '$v${S.t('minutes')}', (v) => _minutes = v),
      ]);

  Widget _gearStep() => _pad([
        _q(S.t('obQGear'), sub: S.t('obQGearSub')),
        for (final (eq, key, icon) in [
          (Equipment.band, 'equipBand', Icons.linear_scale),
          (Equipment.dumbbell, 'equipDumbbell', Icons.fitness_center),
          (Equipment.mat, 'equipMat', Icons.rectangle_outlined),
          (Equipment.bar, 'equipBar', Icons.horizontal_rule),
          (Equipment.kettlebell, 'equipKettlebell', Icons.sports_handball),
        ])
          _option(
              S.t(key),
              _equipment.contains(eq),
              () => setState(() => _equipment.contains(eq)
                  ? _equipment.remove(eq)
                  : _equipment.add(eq)),
              icon: icon),
      ]);

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await pickDate(
      context,
      initial: _birthDate ?? DateTime(now.year - _age, now.month, now.day),
      first: DateTime(now.year - 100),
      last: now,
      helpText: S.t('obBirthDate'),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _birthDate = picked;
      _age = UserProfile.ageOn(picked, DateTime.now());
    });
  }

  Widget _bodyStep() => _pad([
        _q(S.t('obQBody')),
        _pills<String>(const ['m', 'f'], _sex,
            (v) => S.t(v == 'm' ? 'obMale' : 'obFemale'), (v) => _sex = v),
        const SizedBox(height: 22),
        _slide(S.t('obAge'), _age.toDouble(), 14, 85, S.t('obYears'), (v) {
          _age = v.round();
          _birthDate = null; // the number now wins over an earlier birth date
        }),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            style: TextButton.styleFrom(
                foregroundColor:
                    _birthDate == null ? GfColors.textDim : GfColors.neon,
                visualDensity: VisualDensity.compact),
            onPressed: _pickBirthDate,
            child: Text(_birthDate == null
                ? S.t('obAgeByBirth')
                : '${_birthDate!.year}. ${_birthDate!.month}. ${_birthDate!.day}'),
          ),
        ),
        _slide(S.t('obHeight'), _height, 130, 210, S.t('obCm'),
            (v) => _height = v.roundToDouble()),
        _slide(S.t('obWeight'), _weight, 35, 150, S.t('obKg'),
            (v) => _weight = v.roundToDouble()),
      ]);

  static const _monthOptions = [0, 3, 6, 12, 24, 36, 60];
  static const _layoffOptions = [0, 4, 8, 13, 26, 52];

  String _monthsLabel(int m) {
    if (m == 0) return S.t('histNone');
    if (m < 12) return S.t('histMonths').replaceFirst('{n}', '$m');
    return S.t('histYears').replaceFirst('{n}', '${m ~/ 12}');
  }

  String _layoffLabel(int w) {
    if (w == 0) return S.t('layoffNone');
    if (w < 13) return S.t('layoffWeeks').replaceFirst('{n}', '$w');
    return S.t('layoffMonths').replaceFirst('{n}', '${(w / 4.345).round()}');
  }

  /// Experience fades with a layoff, so a second question appears only for
  /// people who have trained before.
  Widget _experienceStep() => _pad([
        _q(S.t('obQExp')),
        _pills<int>(_monthOptions, _monthsTrained, _monthsLabel,
            (v) => _monthsTrained = v),
        if (_monthsTrained > 0) ...[
          const SizedBox(height: 32),
          Text(S.t('layoffQuestion'),
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          _pills<int>(_layoffOptions, _layoffWeeks, _layoffLabel,
              (v) => _layoffWeeks = v),
        ],
      ]);

  Widget _testStep() => _pad([
        _q(S.t('obQTest'), sub: S.t('obQTestSub')),
        _slide(S.t('obMaxPushups'), _maxPushups.toDouble(), 0, 60,
            S.t('obTimes'), (v) => _maxPushups = v.round()),
        _slide(S.t('obMaxSquats'), _maxSquats.toDouble(), 0, 100,
            S.t('obTimes'), (v) => _maxSquats = v.round()),
      ]);

  /// The answer to all the questions: the plan, before the app opens.
  Widget _readyStep() {
    final s = _ready;
    if (s == null || s.days.isEmpty) return const SizedBox.shrink();
    final first = s.days[s.wrap(s.nextIndex)];
    return _pad([
      const SizedBox(height: 8),
      const Icon(Icons.check_circle, color: GfColors.neon, size: 56),
      const SizedBox(height: 14),
      _q(S.t('obReadyTitle'),
          sub: S
              .t('obReadyLine')
              .replaceFirst('{d}', '$_daysPerWeek')
              .replaceFirst('{m}', '$_minutes')),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            color: GfColors.surface, borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.t('obReadyFirst'),
                style: const TextStyle(
                    color: GfColors.textDim,
                    fontSize: 12,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(S.t(first.titleKey),
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            for (final it in first.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                          exerciseByIdOrNull(it.exerciseId)?.name(S.isKo) ??
                              it.exerciseId,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 15)),
                    ),
                    Text(
                        it.timeSec > 0
                            ? '${it.sets}×${it.timeSec}${S.t('seconds')}'
                            : '${it.sets}×${it.reps}',
                        style: const TextStyle(
                            color: GfColors.neon,
                            fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
          ],
        ),
      ),
    ]);
  }
}
