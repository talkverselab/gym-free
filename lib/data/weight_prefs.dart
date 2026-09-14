import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// How the user likes to enter load: kg or lb, and the increment the picker
/// steps by — one default for everything plus per-exercise overrides (a leg
/// press moves in 10 kg, a lateral raise in 1 kg). Logs always store kg;
/// only the picker converts.
class WeightPrefs {
  static const kgPerLb = 0.45359237;
  static const _kUnit = 'weight.unit';
  static const _kStep = 'weight.step';
  static const _kSteps = 'weight.steps';

  /// 'kg' or 'lb'.
  String unit;

  /// Default increment, in [unit].
  double step;

  /// Per-exercise increments, in [unit].
  final Map<String, double> steps;

  WeightPrefs({this.unit = 'kg', this.step = 2.5, Map<String, double>? steps})
      : steps = steps ?? {};

  bool get isKg => unit == 'kg';

  /// The increments offered for the current unit.
  List<double> get choices =>
      isKg ? const [1, 2.5, 5, 10] : const [2.5, 5, 10, 25];

  double stepOf(String exerciseId) => steps[exerciseId] ?? step;

  double toDisplay(double kg) => isKg ? kg : kg / kgPerLb;

  double toKg(double shown) => isKg ? shown : shown * kgPerLb;

  static String trim(double v) =>
      v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

  /// "20 kg" / "45 lb" for a stored kg value.
  String label(double kg) => '${trim(toDisplay(kg))} $unit';

  /// Nearest multiple of [step] for the exercise, in display units.
  double snap(double shown, String exerciseId) {
    final s = stepOf(exerciseId);
    return (shown / s).round() * s;
  }

  static Future<WeightPrefs> load() async {
    final sp = await SharedPreferences.getInstance();
    final unit = sp.getString(_kUnit) ?? 'kg';
    final raw = sp.getString(_kSteps);
    final steps = <String, double>{};
    if (raw != null) {
      try {
        (json.decode(raw) as Map<String, dynamic>)
            .forEach((k, v) => steps[k] = (v as num).toDouble());
      } catch (_) {}
    }
    return WeightPrefs(
      unit: unit,
      step: sp.getDouble(_kStep) ?? (unit == 'kg' ? 2.5 : 5),
      steps: steps,
    );
  }

  Future<void> save() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kUnit, unit);
    await sp.setDouble(_kStep, step);
    await sp.setString(_kSteps, json.encode(steps));
  }
}
