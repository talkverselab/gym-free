import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../logic/rotation.dart';
import '../models/schedule.dart';

/// This week, Monday to Sunday, showing only what happened (review 4.3):
/// a day trained is a lime circle with a check, nothing is promised for the
/// days ahead, so a missed weekday never reads as "behind".
class WeekDoneStrip extends StatelessWidget {
  const WeekDoneStrip({
    super.key,
    required this.today,
    required this.logs,
    this.onTap,
  });

  final DateTime today;
  final Map<String, PerformanceLog> logs;
  final VoidCallback? onTap;

  static DateTime mondayOf(DateTime d) =>
      dateOnly(d).subtract(Duration(days: d.weekday - 1));

  /// Training days in the Monday-based week that holds [today].
  static int trainedThisWeek(DateTime today, Map<String, PerformanceLog> logs) {
    final monday = mondayOf(today);
    var n = 0;
    for (var i = 0; i < 7; i++) {
      final l = logs[dateKeyOf(monday.add(Duration(days: i)))];
      if (l != null && Rotation.trained(l)) n++;
    }
    return n;
  }

  @override
  Widget build(BuildContext context) {
    final ko = S.isKo;
    final wd = ko
        ? const ['월', '화', '수', '목', '금', '토', '일']
        : const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final monday = mondayOf(today);
    final cells = <Widget>[];
    for (var i = 0; i < 7; i++) {
      final d = monday.add(Duration(days: i));
      final log = logs[dateKeyOf(d)];
      final trained = log != null && Rotation.trained(log);
      final isToday = dateOnly(d) == dateOnly(today);
      cells.add(
        Expanded(
          child: Semantics(
            label: trained ? S.t('recDone') : null,
            child: Column(
              children: [
                Text(
                  wd[i],
                  style: GfType.caption.copyWith(
                    color: isToday ? GfColors.text : GfColors.textDim,
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: trained ? GfColors.action : Colors.transparent,
                    border: isToday && !trained
                        ? Border.all(color: GfColors.text, width: 1.6)
                        : null,
                  ),
                  child: trained
                      ? const Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: GfColors.onAction,
                        )
                      : Text(
                          '${d.day}',
                          style: GfType.tabular(GfType.label).copyWith(
                            color: isToday ? GfColors.text : GfColors.textDim,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final row = Row(children: cells);
    if (onTap == null) return row;
    return InkWell(borderRadius: GfRadius.mdAll, onTap: onTap, child: row);
  }
}
