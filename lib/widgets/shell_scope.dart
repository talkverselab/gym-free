import 'package:flutter/widgets.dart';

/// Lets a tab send the user to another tab ("계획 보기" on today opens the
/// plan tab instead of pushing a second copy of it).
class ShellScope extends InheritedWidget {
  const ShellScope({super.key, required this.goTab, required super.child});

  final void Function(int tab) goTab;

  static const today = 0;
  static const plan = 1;
  static const moves = 2;
  static const records = 3;

  static ShellScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellScope>();

  @override
  bool updateShouldNotify(ShellScope old) => false;
}
