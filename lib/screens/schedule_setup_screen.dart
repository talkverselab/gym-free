import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/gym_catalog.dart';
import '../data/side_activities.dart';
import '../data/storage.dart';
import '../logic/acsm_scheduler.dart';
import '../models/models.dart';
import '../models/schedule.dart';
import 'schedule_common.dart';

/// Wizard that collects everything the ACSM scheduler needs:
/// training track -> gear / machines -> split -> session length.
class ScheduleSetupScreen extends StatefulWidget {
  /// Existing config to pre-fill when rebuilding a schedule.
  final ScheduleConfig? initial;

  const ScheduleSetupScreen({super.key, this.initial});

  @override
  State<ScheduleSetupScreen> createState() => _ScheduleSetupScreenState();
}

class _ScheduleSetupScreenState extends State<ScheduleSetupScreen> {
  int _step = 0;

  /// Every track picked (multi-select). The plan mixes them.
  Set<TrainingMode> _modes = {TrainingMode.bodyweight};

  /// Primary track for labels and older code paths: the "heaviest" one.
  TrainingMode get _mode => _modes.contains(TrainingMode.machine)
      ? TrainingMode.machine
      : _modes.contains(TrainingMode.bodyweightGear)
          ? TrainingMode.bodyweightGear
          : TrainingMode.bodyweight;
  SplitType _split = SplitType.split3;
  Set<Equipment> _gear = {};
  Set<String> _machines = kCommonMachines.map((m) => m.id).toSet();
  Goal _goal = Goal.strength;
  int _minutes = 45;
  int _level = 2;
  int _experience = 2;
  bool _returning = false;
  int _age = 30;

  /// activity id -> the side session the user set up for it
  final Map<String, SideSession> _side = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await Storage.loadProfile();
    final init = widget.initial;
    if (!mounted) return;
    setState(() {
      if (p != null) {
        _gear = {...p.equipment}..remove(Equipment.none);
        _goal = p.goal;
        _minutes = p.minutesPerSession;
        _level = p.capacityLevel;
        _experience = p.experienceLevel;
        _returning = p.isReturning;
        _age = p.age;
      }
      if (init != null) {
        _modes = {...init.tracks};
        _split = init.split;
        if (init.gear.isNotEmpty) _gear = {...init.gear};
        if (init.machineIds.isNotEmpty) _machines = {...init.machineIds};
        _goal = init.goal;
        _minutes = init.minutesPerSession;
        for (final side in init.sideSessions) {
          _side[side.activityId] = side;
        }
      }
      _loading = false;
    });
  }

  /// Steps actually shown, given the chosen track.
  List<int> get _steps => [
        0, // mode
        if (_modes.contains(TrainingMode.bodyweightGear)) 1, // gear
        if (_modes.contains(TrainingMode.machine)) 5, // machines
        2, // split
        4, // side activities
        3, // options
      ];

  bool get _isLast => _step == _steps.last;

  // step ids are stable; the order they are shown in is _steps

  String? get _blocker {
    if (_step == 1 && _gear.isEmpty) return S.t('noGearSelected');
    if (_step == 5 && _machines.isEmpty) return S.t('noMachineSelected');
    return null;
  }

  void _next() {
    final blocker = _blocker;
    if (blocker != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(blocker)));
      return;
    }
    if (_isLast) {
      _create();
      return;
    }
    final i = _steps.indexOf(_step);
    setState(() => _step = _steps[i + 1]);
  }

  void _back() {
    final i = _steps.indexOf(_step);
    if (i == 0) {
      Navigator.pop(context);
    } else {
      setState(() => _step = _steps[i - 1]);
    }
  }

  Future<void> _create() async {
    final cfg = ScheduleConfig(
      mode: _mode,
      modes: {..._modes},
      split: _split,
      gear: _modes.contains(TrainingMode.bodyweightGear) ? _gear : const {},
      machineIds:
          _modes.contains(TrainingMode.machine) ? _machines : const {},
      goal: _goal,
      minutesPerSession: _minutes,
      level: _level,
      experienceLevel: _experience,
      returning: _returning,
      age: _age,
      sideSessions: _side.values.toList(),
    );
    final recent = await Storage.recentLogs();
    final prefs = await Storage.loadExercisePrefs();
    final schedule =
        AcsmScheduler.generate(cfg, recent: recent, prefs: prefs);
    await Storage.saveSchedule(schedule,
        reason: widget.initial == null ? 'created' : 'rebuilt');
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final pos = _steps.indexOf(_step) + 1;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: _back),
        title: Text(S.t('makeSchedule'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: LinearProgressIndicator(
            value: pos / _steps.length,
            minHeight: 3,
            backgroundColor: GfColors.surfaceHi,
            valueColor: const AlwaysStoppedAnimation(GfColors.neon),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(child: _body()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _next,
                  child: Text(_isLast ? S.t('makeSchedule') : S.t('next')),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body() => switch (_step) {
        0 => _modeStep(),
        1 => _gearStep(),
        5 => _machineStep(),
        2 => _splitStep(),
        4 => _sideStep(),
        _ => _optionStep(),
      };

  // ---------------- step 0: training track ----------------

  Widget _modeStep() => ListView(
        children: [
          GfSectionTitle(S.t('modeTitle'), sub: S.t('modeBody')),
          _modeCard(TrainingMode.bodyweight, Icons.accessibility_new,
              S.t('modeBodyweight'), S.t('modeBodyweightDesc')),
          _modeCard(TrainingMode.bodyweightGear, Icons.fitness_center,
              S.t('modeGear'), S.t('modeGearDesc')),
          _modeCard(TrainingMode.machine, Icons.sports_gymnastics,
              S.t('modeMachine'), S.t('modeMachineDesc')),
        ],
      );

  Widget _modeCard(TrainingMode mode, IconData icon, String title, String desc) {
    final selected = _modes.contains(mode);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        // multi-select; at least one track stays picked
        onTap: () => setState(() {
          if (selected) {
            if (_modes.length > 1) _modes.remove(mode);
          } else {
            _modes.add(mode);
          }
        }),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: GfColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? GfColors.neon : Colors.transparent,
              width: 1.6,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon,
                  color: selected ? GfColors.neon : GfColors.textDim, size: 26),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(desc,
                        style: const TextStyle(
                            color: GfColors.textDim, fontSize: 13, height: 1.4)),
                  ],
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle, color: GfColors.neon, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- step 1a: home gear ----------------

  Widget _gearStep() {
    const all = [
      Equipment.band,
      Equipment.dumbbell,
      Equipment.mat,
      Equipment.bar,
      Equipment.kettlebell,
    ];
    return ListView(
      children: [
        GfSectionTitle(S.t('gearTitle'), sub: S.t('gearBody')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final e in all)
                FilterChip(
                  label: Text(equipmentLabel(e)),
                  selected: _gear.contains(e),
                  onSelected: (v) => setState(
                      () => v ? _gear.add(e) : _gear.remove(e)),
                  selectedColor: GfColors.neon,
                  labelStyle: TextStyle(
                    color: _gear.contains(e) ? Colors.black : GfColors.text,
                    fontWeight: FontWeight.w600,
                  ),
                  checkmarkColor: Colors.black,
                ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------- step 1b: gym machines ----------------

  Widget _machineStep() {
    final ko = S.isKo;
    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        GfSectionTitle(S.t('machineTitle'), sub: S.t('machineBody')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Text('${_machines.length}${ko ? '' : ' '}${S.t('selectedCount')}',
                  style: const TextStyle(
                      color: GfColors.neon, fontWeight: FontWeight.w700)),
              const Spacer(),
              TextButton(
                onPressed: () => setState(
                    () => _machines = kMachines.map((m) => m.id).toSet()),
                child: Text(S.t('selectAll')),
              ),
              TextButton(
                onPressed: () => setState(() => _machines = {}),
                child: Text(S.t('clearAll'),
                    style: const TextStyle(color: GfColors.textDim)),
              ),
            ],
          ),
        ),
        _machineGroup(S.t('machineCommon'), kCommonMachines, ko),
        _machineGroup(S.t('machineExtra'), kExtraMachines, ko),
      ],
    );
  }

  Widget _machineGroup(String title, List<ExerciseDef> list, bool ko) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, color: GfColors.textDim)),
          ),
          for (final m in list)
            CheckboxListTile(
              value: _machines.contains(m.id),
              onChanged: (v) => setState(() =>
                  v == true ? _machines.add(m.id) : _machines.remove(m.id)),
              activeColor: GfColors.neon,
              checkColor: Colors.black,
              dense: true,
              title: Text(m.name(ko),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                  '${partLabel(m.part)} · ${m.muscles(ko).join(", ")}',
                  style:
                      const TextStyle(color: GfColors.textDim, fontSize: 12)),
            ),
        ],
      );

  // ---------------- step 2: split ----------------

  /// "6-day rotation · each muscle 2x a week ✓"
  String _freqLine(SplitType split) {
    final f = ScheduleConfig.sessionsPerWeek / split.days;
    final n = f == f.roundToDouble() ? f.round().toString() : f.toStringAsFixed(1);
    final ok = f >= 2;
    return '${S.t('rotationLine').replaceFirst('{n}', n)} ${ok ? '✓ ACSM' : '⚠'}';
  }

  Widget _splitStep() => ListView(
        children: [
          GfSectionTitle(S.t('splitTitle'), sub: S.t('splitBody')),
          _splitCard(SplitType.split3, S.t('split3'), S.t('split3Desc')),
          _splitCard(SplitType.split4, S.t('split4'), S.t('split4Desc')),
          _splitCard(SplitType.split5, S.t('split5'), S.t('split5Desc')),
        ],
      );

  Widget _splitCard(SplitType split, String title, String desc) {
    final selected = _split == split;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _split = split),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: GfColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? GfColors.neon : Colors.transparent,
              width: 1.6,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? GfColors.neon : GfColors.surfaceHi,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('${split.days}',
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        color: selected ? Colors.black : GfColors.text)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(desc,
                        style: const TextStyle(
                            color: GfColors.textDim, fontSize: 13, height: 1.4)),
                    const SizedBox(height: 6),
                    Text(_freqLine(split),
                        style: TextStyle(
                            color: ScheduleConfig.sessionsPerWeek / split.days >= 2
                                ? GfColors.neon
                                : GfColors.orange,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- step 4: side activities ----------------

  Widget _sideStep() {
    final ko = S.isKo;
    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        GfSectionTitle(S.t('sideTitle'), sub: S.t('sideBody')),
        for (final a in kSideActivities) _sideTile(a, ko),
      ],
    );
  }

  Widget _sideTile(SideActivityDef a, bool ko) {
    final picked = _side[a.id];
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: picked != null,
              activeColor: GfColors.neon,
              checkColor: Colors.black,
              secondary: Icon(a.icon,
                  color: picked != null ? GfColors.neon : GfColors.textDim),
              title: Text(a.name(ko),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(a.desc(ko),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: GfColors.textDim, fontSize: 12)),
              onChanged: (v) => setState(() {
                if (v == true) {
                  _side[a.id] = SideSession(
                      activityId: a.id,
                      weekday: DateTime.sunday,
                      minutes: a.defaultMinutes);
                } else {
                  _side.remove(a.id);
                }
              }),
            ),
            if (picked != null) ...[
              Text(S.t('sideWhichDay'),
                  style: const TextStyle(color: GfColors.textDim, fontSize: 12)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: [
                  for (var d = DateTime.monday; d <= DateTime.sunday; d++)
                    ChoiceChip(
                      label: Text(weekdayLabel(d)),
                      selected: picked.weekday == d,
                      selectedColor: GfColors.neon,
                      labelStyle: TextStyle(
                          color: picked.weekday == d
                              ? Colors.black
                              : GfColors.text,
                          fontWeight: FontWeight.w700),
                      onSelected: (_) => setState(
                          () => _side[a.id] = picked.copyWith(weekday: d)),
                    ),
                ],
              ),
              Row(
                children: [
                  Text(S.t('sideMinutes'),
                      style: const TextStyle(fontSize: 13)),
                  Expanded(
                    child: Slider(
                      value: picked.minutes.toDouble().clamp(10, 300),
                      min: 10,
                      max: 300,
                      divisions: 29,
                      activeColor: GfColors.neon,
                      label: '${picked.minutes}',
                      onChanged: (v) => setState(() => _side[a.id] =
                          picked.copyWith(minutes: v.round())),
                    ),
                  ),
                  SizedBox(
                    width: 52,
                    child: Text('${picked.minutes}${S.t('minutes')}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                            color: GfColors.neon, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------- step 3: goal + session length ----------------

  Widget _optionStep() => ListView(
        children: [
          GfSectionTitle(S.t('optionTitle')),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Text(S.t('obGoalTitle'),
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final g in Goal.values)
                  ChoiceChip(
                    label: Text(switch (g) {
                      Goal.strength => S.t('goalStrength'),
                      Goal.weightLoss => S.t('goalWeightLoss'),
                      Goal.endurance => S.t('goalEndurance'),
                      Goal.habit => S.t('goalHabit'),
                    }),
                    selected: _goal == g,
                    onSelected: (_) => setState(() => _goal = g),
                    selectedColor: GfColors.neon,
                    labelStyle: TextStyle(
                      color: _goal == g ? Colors.black : GfColors.text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(S.t('sessionMinutes'),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                Text('$_minutes${S.t('minutes')}',
                    style: const TextStyle(
                        color: GfColors.neon, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          Slider(
            value: _minutes.toDouble(),
            min: 20,
            max: 90,
            divisions: 14,
            activeColor: GfColors.neon,
            label: '$_minutes',
            onChanged: (v) => setState(() => _minutes = v.round()),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified_outlined,
                          color: GfColors.cyan, size: 18),
                      const SizedBox(width: 8),
                      Text(S.t('acsmTipTitle'),
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(S.t('acsmTipBody'),
                      style: const TextStyle(
                          color: GfColors.textDim, fontSize: 12.5, height: 1.6)),
                ],
              ),
            ),
          ),
        ],
      );
}
