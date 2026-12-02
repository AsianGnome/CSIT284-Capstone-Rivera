import 'package:flutter/material.dart';

const _seed = Color(0xFF5B5BD6);

const _pageTransitions = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: ZoomPageTransitionsBuilder(),
    TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
    TargetPlatform.windows: ZoomPageTransitionsBuilder(),
    TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
    TargetPlatform.linux: ZoomPageTransitionsBuilder(),
    TargetPlatform.fuchsia: ZoomPageTransitionsBuilder(),
  },
);

ThemeData buildTheme(Brightness brightness) {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    ),
    pageTransitionsTheme: _pageTransitions,
  );
}

const _palette = [
  Color(0xFF5B5BD6), // indigo
  Color(0xFF0E9F9E), // teal
  Color(0xFFE5484D), // red
  Color(0xFFD97706), // amber
  Color(0xFF8E4EC6), // purple
  Color(0xFF3E9B4F), // green
  Color(0xFF0090FF), // blue
  Color(0xFFE93D82), // pink
];

/// Same course code always gets the same color.
Color colorForCourse(String code) {
  final sum = code.codeUnits.fold<int>(0, (a, b) => a + b);
  return _palette[sum % _palette.length];
}

IconData iconForSubject(String subject) {
  final s = subject.toLowerCase();
  if (s.contains('database')) return Icons.storage_rounded;
  if (s.contains('data')) return Icons.account_tree_rounded;
  if (s.contains('mobile')) return Icons.phone_android_rounded;
  if (s.contains('web')) return Icons.language_rounded;
  if (s.contains('physical')) return Icons.fitness_center_rounded;
  if (s.contains('ethics')) return Icons.balance_rounded;
  if (s.contains('capstone')) return Icons.rocket_launch_rounded;
  return Icons.menu_book_rounded;
}