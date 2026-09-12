import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'strings.dart';
import 'theme.dart';

/// One app, two phones: the same screens should feel native on a Galaxy
/// and on an iPhone. Material widgets with `.adaptive` constructors handle
/// most of it (dialogs, switches, progress, page transitions); the few
/// places that need a different widget altogether go through here.
bool isCupertino(BuildContext context) {
  final p = Theme.of(context).platform;
  return p == TargetPlatform.iOS || p == TargetPlatform.macOS;
}

/// Date picker: Material calendar on Android, the iOS spinning wheel in a
/// bottom sheet on iPhone. Returns null when dismissed.
Future<DateTime?> pickDate(
  BuildContext context, {
  required DateTime initial,
  required DateTime first,
  required DateTime last,
  String? helpText,
}) async {
  if (!isCupertino(context)) {
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
      helpText: helpText,
    );
  }
  var value = initial;
  return showCupertinoModalPopup<DateTime>(
    context: context,
    builder: (ctx) => Container(
      height: 320,
      padding: const EdgeInsets.only(top: 6),
      color: GfColors.surface,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CupertinoButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(S.t('back')),
                ),
                if (helpText != null)
                  Text(helpText,
                      style: const TextStyle(
                          color: GfColors.textDim,
                          fontWeight: FontWeight.w700)),
                CupertinoButton(
                  onPressed: () => Navigator.pop(ctx, value),
                  child: Text(S.t('save'),
                      style: const TextStyle(
                          color: GfColors.neon, fontWeight: FontWeight.w800)),
                ),
              ],
            ),
            Expanded(
              child: CupertinoTheme(
                data: const CupertinoThemeData(
                  brightness: Brightness.dark,
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle:
                        TextStyle(color: GfColors.text, fontSize: 20),
                  ),
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: initial,
                  minimumDate: first,
                  maximumDate: last,
                  onDateTimeChanged: (d) => value = d,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
