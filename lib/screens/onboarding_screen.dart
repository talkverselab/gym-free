import 'package:flutter/material.dart';

import '../core/adaptive.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../data/storage.dart';
import '../logic/acsm_scheduler.dart';
import '../logic/level_model.dart';
import '../models/models.dart';
import '../models/schedule.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onDone;
  const OnboardingScreen({super.key, required this.onDone});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _page = PageController();
  int _step = 0;

  // collected values
  final _height = TextEditingController(text: '170');
  final _weight = TextEditingController(text: '70');
  final _age = TextEditingController(text: '30');
  DateTime? _birthDate;
  String _sex = 'm';
  Goal _goal = Goal.strength;
  int _daysPerWeek = 3;
  int _minutes = 30;
  final Set<Equipment> _equipment = {};
  final _maxPushups = TextEditingController(text: '10');
  final _maxSquats = TextEditingController(text: '20');

  // training history, for the experience level
  int _monthsTrained = 0;
  int _layoffWeeks = 0;

  static const _stepCount = 7;

  void _next() {
    if (_step < _stepCount - 1) {
      _page.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    } else {
      _finish();
    }
  }

  void _back() {
    if (_step > 0) {
      _page.previousPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  Future<void> _finish() async {
    final profile = UserProfile(
      heightCm: double.tryParse(_height.text) ?? 170,
      weightKg: double.tryParse(_weight.text) ?? 70,
      age: int.tryParse(_age.text) ?? 30,
      birthDate: _birthDate,
      sex: _sex,
      goal: _goal,
      daysPerWeek: _daysPerWeek,
      minutesPerSession: _minutes,
      equipment: _equipment,
      maxPushups: int.tryParse(_maxPushups.text) ?? 5,
      maxSquats: int.tryParse(_maxSquats.text) ?? 10,
      monthsTrained: _monthsTrained,
      layoffWeeks: _monthsTrained == 0 ? 0 : _layoffWeeks,
    );
    await Storage.saveProfile(profile);
    // a first schedule straight from the answers, so home has a workout the
    // moment onboarding ends; the schedule tab can refine it later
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
    await Storage.saveSchedule(AcsmScheduler.generate(cfg), reason: 'onboarding');
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  for (var i = 0; i < _stepCount; i++)
                    Expanded(
                      child: Container(
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: i <= _step ? GfColors.neon : GfColors.surfaceHi,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _page,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _step = i),
                children: [
                  _welcome(),
                  _bodyInfo(),
                  _goalStep(),
                  _scheduleStep(),
                  _equipmentStep(),
                  _historyStep(),
                  _testStep(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (_step > 0)
                    OutlinedButton(onPressed: _back, child: Text(S.t('back'))),
                  const Spacer(),
                  FilledButton(
                    onPressed: _next,
                    child: Text(_step == 0
                        ? S.t('obStart')
                        : _step == _stepCount - 1
                            ? S.t('obFinish')
                            : S.t('next')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pad(List<Widget> children) => ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        children: children,
      );

  Widget _title(String s) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Text(s,
            style: const TextStyle(
                fontSize: 26, fontWeight: FontWeight.w800, color: GfColors.text)),
      );

  Widget _welcome() => _pad([
        const SizedBox(height: 40),
        Center(
          child: Image.asset('assets/icon/icon_fg.png', width: 180, height: 180),
        ),
        const SizedBox(height: 24),
        Center(
          child: Text(S.t('obWelcomeTitle'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(S.t('obWelcomeBody'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: GfColors.textDim, height: 1.5)),
        ),
        const SizedBox(height: 16),
        Center(
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'ko', label: Text('한국어')),
              ButtonSegment(value: 'en', label: Text('English')),
            ],
            selected: {S.lang.value},
            onSelectionChanged: (v) {
              S.lang.value = v.first;
              Storage.saveLang(v.first);
              setState(() {});
            },
          ),
        ),
        const SizedBox(height: 28),
        // After a reinstall the records live on the server: sign in here and
        // they come straight back, no need to fill the questionnaire again.
        Center(
          child: TextButton.icon(
            icon: const Icon(Icons.cloud_download_outlined),
            label: Text(S.t('obHaveAccount')),
            onPressed: _restoreFromAccount,
          ),
        ),
      ]);

  Future<void> _restoreFromAccount() async {
    final ok = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const LoginScreen()));
    if (ok != true || !mounted) return;
    final restored = await Storage.loadProfile() != null;
    if (!mounted) return;
    if (restored) {
      widget.onDone();
    } else {
      // signed in, but the account has no profile yet: carry on setting up
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.t('obNoRemoteProfile'))));
      _next();
    }
  }

  Widget _numField(String label, TextEditingController c, {String? helper}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: label,
            helperText: helper,
            helperStyle:
                const TextStyle(color: GfColors.textDim, fontSize: 12),
          ),
        ),
      );

  /// Age either way: type the number, or give a birth date and let the app
  /// work it out — and keep it right as birthdays pass.
  Widget _ageField() {
    final b = _birthDate;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(S.t('obAgeByNumber'))),
              ButtonSegment(value: true, label: Text(S.t('obAgeByBirth'))),
            ],
            selected: {b != null},
            showSelectedIcon: false,
            onSelectionChanged: (v) async {
              if (!v.first) {
                setState(() => _birthDate = null);
                return;
              }
              await _pickBirthDate();
            },
          ),
          const SizedBox(height: 10),
          if (b == null)
            _numField(S.t('obAge'), _age, helper: S.t('obAgeHint'))
          else
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _pickBirthDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: S.t('obBirthDate'),
                  helperText: S.t('obAgeFromBirth')
                      .replaceFirst('{n}', '${UserProfile.ageOn(b, DateTime.now())}'),
                  helperStyle:
                      const TextStyle(color: GfColors.neon, fontSize: 12),
                  suffixIcon: const Icon(Icons.event, color: GfColors.textDim),
                ),
                child: Text(
                  '${b.year}. ${b.month}. ${b.day}',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final initial = _birthDate ??
        DateTime(now.year - (int.tryParse(_age.text) ?? 30), now.month, now.day);
    final picked = await pickDate(
      context,
      initial: initial,
      first: DateTime(now.year - 100),
      last: now,
      helpText: S.t('obBirthDate'),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _birthDate = picked;
      _age.text = '${UserProfile.ageOn(picked, DateTime.now())}';
    });
  }

  Widget _bodyInfo() => _pad([
        _title(S.t('obBodyTitle')),
        _numField(S.t('obHeight'), _height),
        _numField(S.t('obWeight'), _weight),
        _ageField(),
        const SizedBox(height: 6),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'm', label: Text(S.t('obMale'))),
            ButtonSegment(value: 'f', label: Text(S.t('obFemale'))),
          ],
          selected: {_sex},
          onSelectionChanged: (v) => setState(() => _sex = v.first),
        ),
      ]);

  Widget _goalStep() => _pad([
        _title(S.t('obGoalTitle')),
        for (final g in Goal.values)
          Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            color: _goal == g ? GfColors.neon.withValues(alpha: 0.15) : GfColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                  color: _goal == g ? GfColors.neon : Colors.transparent, width: 1.4),
            ),
            child: ListTile(
              title: Text(S.t(_goalKey(g))),
              trailing: _goal == g
                  ? const Icon(Icons.check_circle, color: GfColors.neon)
                  : null,
              onTap: () => setState(() => _goal = g),
            ),
          ),
      ]);

  static String _goalKey(Goal g) => switch (g) {
        Goal.strength => 'goalStrength',
        Goal.weightLoss => 'goalWeightLoss',
        Goal.endurance => 'goalEndurance',
        Goal.habit => 'goalHabit',
      };

  Widget _scheduleStep() => _pad([
        _title(S.t('obScheduleTitle')),
        Text(S.t('obDaysPerWeek'), style: const TextStyle(color: GfColors.textDim)),
        Slider(
          value: _daysPerWeek.toDouble(),
          min: 1,
          max: 7,
          divisions: 6,
          activeColor: GfColors.neon,
          label: '$_daysPerWeek',
          onChanged: (v) => setState(() => _daysPerWeek = v.round()),
        ),
        Center(
            child: Text('$_daysPerWeek',
                style: const TextStyle(
                    fontSize: 32, fontWeight: FontWeight.w800, color: GfColors.neon))),
        const SizedBox(height: 24),
        Text(S.t('obMinutes'), style: const TextStyle(color: GfColors.textDim)),
        Slider(
          value: _minutes.toDouble(),
          min: 10,
          max: 90,
          divisions: 16,
          activeColor: GfColors.cyan,
          label: '$_minutes',
          onChanged: (v) => setState(() => _minutes = v.round()),
        ),
        Center(
            child: Text('$_minutes${S.t('minutes')}',
                style: const TextStyle(
                    fontSize: 32, fontWeight: FontWeight.w800, color: GfColors.cyan))),
      ]);

  Widget _equipmentStep() => _pad([
        _title(S.t('obEquipTitle')),
        Text(S.t('obEquipNone'),
            style: const TextStyle(color: GfColors.textDim, height: 1.4)),
        const SizedBox(height: 16),
        for (final (eq, key, icon) in [
          (Equipment.band, 'equipBand', Icons.linear_scale),
          (Equipment.dumbbell, 'equipDumbbell', Icons.fitness_center),
          (Equipment.mat, 'equipMat', Icons.rectangle_outlined),
          (Equipment.bar, 'equipBar', Icons.horizontal_rule),
          (Equipment.kettlebell, 'equipKettlebell', Icons.sports_handball),
        ])
          Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            color: _equipment.contains(eq)
                ? GfColors.neon.withValues(alpha: 0.15)
                : GfColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                  color: _equipment.contains(eq) ? GfColors.neon : Colors.transparent,
                  width: 1.4),
            ),
            child: CheckboxListTile(
              value: _equipment.contains(eq),
              secondary: Icon(icon, color: GfColors.cyan),
              title: Text(S.t(key)),
              activeColor: GfColors.neon,
              checkColor: Colors.black,
              onChanged: (v) => setState(() {
                if (v == true) {
                  _equipment.add(eq);
                } else {
                  _equipment.remove(eq);
                }
              }),
            ),
          ),
      ]);

  static const _monthOptions = [0, 1, 3, 6, 12, 24, 36, 60];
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

  Widget _chips<T>(List<T> options, T selected, String Function(T) label,
          ValueChanged<T> onPick) =>
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final o in options)
            ChoiceChip(
              label: Text(label(o)),
              selected: o == selected,
              selectedColor: GfColors.neon,
              labelStyle: TextStyle(
                  color: o == selected ? Colors.black : GfColors.text,
                  fontWeight: FontWeight.w600),
              onSelected: (_) => setState(() => onPick(o)),
            ),
        ],
      );

  /// Experience decays with a layoff (12-week half-life, 35 % floor), so the
  /// preview shows how much of the history still counts.
  Widget _historyStep() {
    final kept = (LevelModel.retained(_layoffWeeks) * 100).round();
    final level = LevelModel.experienceLevel(
        monthsTrained: _monthsTrained, layoffWeeks: _layoffWeeks);
    return _pad([
      _title(S.t('histTitle')),
      Text(S.t('histBody'),
          style: const TextStyle(color: GfColors.textDim, height: 1.5)),
      const SizedBox(height: 20),
      Text(S.t('histQuestion'),
          style: const TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 10),
      _chips<int>(_monthOptions, _monthsTrained, _monthsLabel,
          (v) => _monthsTrained = v),
      if (_monthsTrained > 0) ...[
        const SizedBox(height: 24),
        Text(S.t('layoffQuestion'),
            style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        _chips<int>(_layoffOptions, _layoffWeeks, _layoffLabel,
            (v) => _layoffWeeks = v),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: GfColors.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            S
                .t('histPreview')
                .replaceFirst('{p}', '$kept')
                .replaceFirst('{l}', '$level')
                + (LevelModel.isReturning(layoffWeeks: _layoffWeeks)
                    ? '\n${S.t('histReturning')}'
                    : ''),
            style: const TextStyle(fontSize: 13, height: 1.5),
          ),
        ),
      ],
    ]);
  }

  Widget _testStep() => _pad([
        _title(S.t('obTestTitle')),
        Text(S.t('obTestBody'),
            style: const TextStyle(color: GfColors.textDim, height: 1.4)),
        const SizedBox(height: 20),
        _numField(S.t('obMaxPushups'), _maxPushups),
        _numField(S.t('obMaxSquats'), _maxSquats),
        // optional: the plan starts from the defaults and the rule engine
        // adjusts it from the first logged weeks anyway
        Center(
          child: TextButton(
            onPressed: _finish,
            child: Text(S.t('obTestSkip'),
                style: const TextStyle(color: GfColors.textDim)),
          ),
        ),
      ]);
}
