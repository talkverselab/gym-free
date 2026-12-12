import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../models/models.dart';
import '../widgets/exercise_illustration.dart';

/// Multi-select from the whole catalogue — used to log a day the user put
/// together themselves instead of one of the split's sessions. Returns the
/// chosen exercise ids in the order they were tapped, or null on back.
class ExercisePickerScreen extends StatefulWidget {
  final List<String> initial;

  const ExercisePickerScreen({super.key, this.initial = const []});

  static Future<List<String>?> open(BuildContext context,
          {List<String> initial = const []}) =>
      Navigator.of(context).push<List<String>>(MaterialPageRoute(
          builder: (_) => ExercisePickerScreen(initial: initial)));

  @override
  State<ExercisePickerScreen> createState() => _ExercisePickerScreenState();
}

class _ExercisePickerScreenState extends State<ExercisePickerScreen> {
  late final List<String> _picked = [...widget.initial];
  Equipment? _filter;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final ko = S.isKo;
    final q = _query.trim().toLowerCase();
    final list = kAllExercises.where((e) {
      if (_filter != null && e.equipment != _filter) return false;
      if (q.isEmpty) return true;
      return e.nameKo.toLowerCase().contains(q) ||
          e.nameEn.toLowerCase().contains(q);
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('pickerTitle'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: S.t('pickerSearch'),
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
                filled: true,
                fillColor: GfColors.surface,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final (eq, label) in [
                  (null, S.t('trFilterAll')),
                  (Equipment.none, S.t('bodyweight')),
                  (Equipment.band, S.t('equipBand')),
                  (Equipment.dumbbell, S.t('equipDumbbell')),
                  (Equipment.mat, S.t('equipMat')),
                  (Equipment.bar, S.t('equipBar')),
                  (Equipment.kettlebell, S.t('equipKettlebell')),
                  (Equipment.machine, S.t('modeMachine')),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: _filter == eq,
                      selectedColor: GfColors.neon,
                      labelStyle: TextStyle(
                          color: _filter == eq ? Colors.black : GfColors.text,
                          fontWeight: FontWeight.w600,
                          fontSize: 12),
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => setState(() => _filter = eq),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final e = list[i];
                final on = _picked.contains(e.id);
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 3),
                  color: on ? const Color(0xFF1E2A12) : GfColors.surface,
                  child: ListTile(
                    onTap: () => setState(() {
                      if (on) {
                        _picked.remove(e.id);
                      } else {
                        _picked.add(e.id);
                      }
                    }),
                    leading: SizedBox(
                      width: 44,
                      height: 44,
                      child: ExerciseIllustration(exerciseId: e.id, height: 44),
                    ),
                    title: Text(e.name(ko),
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      (ko ? e.musclesKo : e.musclesEn).take(3).join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: GfColors.textDim, fontSize: 12),
                    ),
                    trailing: Icon(
                      on ? Icons.check_circle : Icons.circle_outlined,
                      color: on ? GfColors.neon : GfColors.textDim,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _picked.isEmpty
                ? null
                : () => Navigator.pop(context, List<String>.from(_picked)),
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50)),
            child: Text(
                S.t('pickerDone').replaceFirst('{n}', '${_picked.length}')),
          ),
        ),
      ),
    );
  }
}
