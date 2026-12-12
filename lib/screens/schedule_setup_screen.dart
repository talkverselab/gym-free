import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/side_activities.dart';
import '../data/storage.dart';
import '../logic/acsm_scheduler.dart';
import '../models/models.dart';
import '../models/schedule.dart';
import '../widgets/gf_icon.dart';
import '../widgets/plan_pickers.dart';
import 'schedule_common.dart';

/// "Plan settings": everything the scheduler needs on one screen, filled in
/// from the onboarding answers or the current plan (review 4.4). The old
/// five-step wizard asked again what onboarding had already asked.
class ScheduleSetupScreen extends StatefulWidget {
  /// Existing config to pre-fill when rebuilding a schedule. When null the
  /// saved plan's config is used, then the profile.
  final ScheduleConfig? initial;

  const ScheduleSetupScreen({super.key, this.initial});

  @override
  State<ScheduleSetupScreen> createState() => _ScheduleSetupScreenState();
}

class _ScheduleSetupScreenState extends State<ScheduleSetupScreen> {
  TrainWhere _where = TrainWhere.bodyweight;
  Set<Equipment> _gear = {};
  Set<String> _machines = MachinePicker.common;
  Goal _goal = Goal.strength;
  int _minutes = 30;
  SplitType _split = SplitType.split3;
  int _level = 2;
  int _experience = 2;
  bool _returning = false;
  int _age = 30;

  /// An older plan that mixed gym machines with home gear keeps its gear
  /// while the gym stays picked.
  bool _gymKeepsGear = false;

  /// activity id -> the side session the user set up for it
  final Map<String, SideSession> _side = {};
  bool _loading = true;
  bool _rebuild = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await Storage.loadProfile();
    final init = widget.initial ?? (await Storage.loadSchedule())?.config;
    if (!mounted) return;
    setState(() {
      if (p != null) {
        _where = TrainWhereX.ofEquipment(p.equipment);
        _gear = {...p.equipment}
          ..remove(Equipment.none)
          ..remove(Equipment.machine);
        _goal = p.goal;
        _minutes = p.minutesPerSession;
        _level = p.capacityLevel;
        _experience = p.experienceLevel;
        _returning = p.isReturning;
        _age = p.age == 0 ? 30 : p.age;
      }
      _split = recommendedSplit(_experience).split;
      if (init != null) {
        _rebuild = true;
        _where = TrainWhereX.ofModes(init.tracks);
        _gymKeepsGear =
            _where == TrainWhere.gym &&
            init.has(TrainingMode.bodyweightGear) &&
            init.gear.isNotEmpty;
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

  String? get _blocker {
    if (_where == TrainWhere.homeGear && _gear.isEmpty) {
      return S.t('noGearSelected');
    }
    if (_where == TrainWhere.gym && _machines.isEmpty) {
      return S.t('noMachineSelected');
    }
    return null;
  }

  Future<void> _create() async {
    final blocker = _blocker;
    if (blocker != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(blocker)));
      return;
    }
    final modes = {
      _where.mode,
      if (_gymKeepsGear && _where == TrainWhere.gym)
        TrainingMode.bodyweightGear,
    };
    final cfg = ScheduleConfig(
      mode: _where.mode,
      modes: modes,
      split: _split,
      gear: modes.contains(TrainingMode.bodyweightGear) ? _gear : const {},
      machineIds: _where == TrainWhere.gym ? _machines : const {},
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
    final schedule = AcsmScheduler.generate(cfg, recent: recent, prefs: prefs);
    await Storage.saveSchedule(
      schedule,
      reason: _rebuild ? 'rebuilt' : 'created',
    );
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: Text(S.t('setupTitle'))),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                _section(S.t('setupWhere'), _whereRow()),
                if (_where == TrainWhere.homeGear ||
                    (_where == TrainWhere.gym && _gymKeepsGear))
                  _section(S.t('setupGear'), _gearSummary()),
                if (_where == TrainWhere.gym)
                  _section(S.t('setupMachines'), _machineSummary()),
                _section(S.t('setupGoal'), _goalChips()),
                _section(S.t('setupMinutes'), _minutesRow()),
                _section(S.t('setupSplit'), _splitRow()),
                _section(
                  S.t('setupSide'),
                  _sideList(),
                  sub: S.t('setupSideSub'),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: _create,
                  child: Text(S.t('setupSave')),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ pieces

  Widget _section(String title, Widget child, {String? sub}) => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: GfType.title2),
        if (sub != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              sub,
              style: GfType.label.copyWith(color: GfColors.textDim),
            ),
          ),
        const SizedBox(height: 10),
        child,
      ],
    ),
  );

  /// Equal-width segments: one tap picks, the pick is filled lime.
  Widget _segments<T>(
    List<T> options,
    T selected,
    Widget Function(T, bool) cell,
    ValueChanged<T> onPick, {
    double height = 48,
  }) => Row(
    children: [
      for (var i = 0; i < options.length; i++) ...[
        if (i > 0) const SizedBox(width: 6),
        Expanded(
          child: Material(
            color: options[i] == selected ? GfColors.action : GfColors.surface,
            borderRadius: BorderRadius.circular(GfRadius.sm),
            child: InkWell(
              borderRadius: BorderRadius.circular(GfRadius.sm),
              onTap: () => setState(() => onPick(options[i])),
              child: SizedBox(
                height: height,
                child: Center(child: cell(options[i], options[i] == selected)),
              ),
            ),
          ),
        ),
      ],
    ],
  );

  TextStyle _cellStyle(bool on) => GfType.label.copyWith(
    fontWeight: FontWeight.w700,
    color: on ? GfColors.onAction : GfColors.text,
  );

  Widget _whereRow() => _segments<TrainWhere>(
    TrainWhere.values,
    _where,
    (w, on) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GfIconView(
            w.icon,
            size: 22,
            color: on ? GfColors.onAction : GfColors.textDim,
          ),
          const SizedBox(height: 4),
          Text(
            w.label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: _cellStyle(on),
          ),
        ],
      ),
    ),
    (w) => _where = w,
    height: 76,
  );

  Widget _summary(String text, VoidCallback onChange) => Container(
    padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
    decoration: BoxDecoration(
      color: GfColors.surface,
      borderRadius: BorderRadius.circular(GfRadius.sm),
    ),
    child: Row(
      children: [
        Expanded(child: Text(text, style: GfType.body)),
        TextButton(onPressed: onChange, child: Text(S.t('setupChange'))),
      ],
    ),
  );

  Widget _gearSummary() => _summary(
    _gear.isEmpty
        ? S.t('setupNoGear')
        : [
            for (final e in kHomeGear)
              if (_gear.contains(e)) gearName(e),
          ].join(' · '),
    () => _pickInSheet(
      (setSheet) => GearPicker(
        selected: _gear,
        onChanged: (v) => setSheet(() => _gear = v),
      ),
    ),
  );

  Widget _machineSummary() => _summary(
    S.t('machinesPicked').replaceFirst('{n}', '${_machines.length}'),
    () => _pickInSheet(
      (setSheet) => MachinePicker(
        selected: _machines,
        onChanged: (v) => setSheet(() => _machines = v),
      ),
      tall: true,
    ),
  );

  /// Opens a picker in an opaque sheet; changes apply as they are made.
  Future<void> _pickInSheet(
    Widget Function(void Function(VoidCallback) setSheet) picker, {
    bool tall = false,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: GfColors.bg,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          void update(VoidCallback fn) {
            setSheet(fn);
            setState(() {});
          }

          return SafeArea(
            child: SizedBox(
              height: tall ? MediaQuery.sizeOf(ctx).height * 0.8 : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: picker(update),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(S.t('close')),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  static String _goalKey(Goal g) => switch (g) {
    Goal.strength => 'goalStrength',
    Goal.weightLoss => 'goalWeightLoss',
    Goal.endurance => 'goalEndurance',
    Goal.habit => 'goalHabit',
  };

  Widget _goalChips() => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final g in Goal.values)
        PickChip(
          label: S.t(_goalKey(g)),
          selected: _goal == g,
          onSelected: (_) => setState(() => _goal = g),
        ),
    ],
  );

  Widget _minutesRow() {
    final options = {20, 30, 45, 60, 90, _minutes}.toList()..sort();
    return _segments<int>(
      options,
      _minutes,
      (m, on) =>
          Text('$m${S.t('minutes')}', maxLines: 1, style: _cellStyle(on)),
      (m) => _minutes = m,
    );
  }

  Widget _splitRow() {
    final rec = recommendedSplit(_experience);
    // with the secondary appearances, a 4-way split still hits every part
    // 3x a week (see ScheduleConfig.weeklyFrequency)
    final f = ScheduleConfig(
      mode: _where.mode,
      split: _split,
      goal: _goal,
      minutesPerSession: _minutes,
      level: _level,
    ).weeklyFrequency;
    final n = f == f.roundToDouble()
        ? f.round().toString()
        : f.toStringAsFixed(1);
    final line = _split == rec.split
        ? S.t(rec.reasonKey)
        : S.t('setupSplitFreq').replaceFirst('{n}', n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _segments<SplitType>(
          SplitType.values,
          _split,
          (sp, on) => Text(
            S.t('setupSplitPick').replaceFirst('{n}', '${sp.days}'),
            style: _cellStyle(on),
          ),
          (sp) => _split = sp,
        ),
        const SizedBox(height: 8),
        Text(
          line,
          style: GfType.label.copyWith(
            color: f >= 2 ? GfColors.textDim : GfColors.warn,
          ),
        ),
      ],
    );
  }

  Widget _sideList() {
    final ko = S.isKo;
    return Column(
      children: [for (final a in kSideActivities) _sideTile(a, ko)],
    );
  }

  Widget _sideTile(SideActivityDef a, bool ko) {
    final picked = _side[a.id];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: GfColors.surface,
        borderRadius: BorderRadius.circular(GfRadius.sm),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CheckboxListTile(
              value: picked != null,
              activeColor: GfColors.action,
              checkColor: GfColors.onAction,
              secondary: Icon(
                a.icon,
                color: picked != null ? GfColors.action : GfColors.textDim,
              ),
              title: Text(
                a.name(ko),
                style: GfType.body.copyWith(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                a.desc(ko),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GfType.caption.copyWith(color: GfColors.textDim),
              ),
              onChanged: (v) => setState(() {
                if (v == true) {
                  _side[a.id] = SideSession(
                    activityId: a.id,
                    weekday: DateTime.sunday,
                    minutes: a.defaultMinutes,
                  );
                } else {
                  _side.remove(a.id);
                }
              }),
            ),
            if (picked != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.t('sideWhichDay'),
                      style: GfType.caption.copyWith(color: GfColors.textDim),
                    ),
                    const SizedBox(height: 6),
                    // seven fixed-width days: Sunday never wraps to a new line
                    _segments<int>(
                      [
                        for (var d = DateTime.monday; d <= DateTime.sunday; d++)
                          d,
                      ],
                      picked.weekday,
                      (d, on) => Text(weekdayLabel(d), style: _cellStyle(on)),
                      (d) => _side[a.id] = picked.copyWith(weekday: d),
                      height: 40,
                    ),
                    Row(
                      children: [
                        Text(S.t('sideMinutes'), style: GfType.label),
                        Expanded(
                          child: Slider(
                            value: picked.minutes.toDouble().clamp(10, 300),
                            min: 10,
                            max: 300,
                            divisions: 29,
                            activeColor: GfColors.action,
                            label: '${picked.minutes}',
                            onChanged: (v) => setState(
                              () => _side[a.id] = picked.copyWith(
                                minutes: v.round(),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 56,
                          child: Text(
                            '${picked.minutes}${S.t('minutes')}',
                            textAlign: TextAlign.right,
                            style: GfType.label.copyWith(
                              color: GfColors.action,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
