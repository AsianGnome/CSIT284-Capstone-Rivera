// ignore_for_file: deprecated_member_use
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

/// Colors used when a class is set to "Auto" (based on the course code).
const _autoPalette = [
  Color(0xFF5B5BD6), // indigo
  Color(0xFF0E9F9E), // teal
  Color(0xFFE5484D), // red
  Color(0xFFD97706), // amber
  Color(0xFF8E4EC6), // purple
  Color(0xFF3E9B4F), // green
  Color(0xFF0090FF), // blue
  Color(0xFFE93D82), // pink
];

/// Colors the user can choose from in the Add/Edit form.
const List<Color> classColors = [
  Color(0xFF5B5BD6), // indigo
  Color(0xFF0090FF), // blue
  Color(0xFF0E9F9E), // teal
  Color(0xFF3E9B4F), // green
  Color(0xFFD97706), // amber
  Color(0xFFF76B15), // orange
  Color(0xFFE5484D), // red
  Color(0xFFE93D82), // pink
  Color(0xFF8E4EC6), // purple
  Color(0xFF64748B), // slate
];

int colorToInt(Color c) => c.value;

/// Same course code always gets the same Auto color.
Color colorForCourse(String code) {
  final sum = code.codeUnits.fold<int>(0, (a, b) => a + b);
  return _autoPalette[sum % _autoPalette.length];
}

/// Icons the user can choose from in the Add/Edit form.
const Map<String, IconData> classIcons = {
  'book': Icons.menu_book_rounded,
  'code': Icons.code_rounded,
  'computer': Icons.computer_rounded,
  'rocket': Icons.rocket_launch_rounded,
  'database': Icons.storage_rounded,
  'tree': Icons.account_tree_rounded,
  'phone': Icons.phone_android_rounded,
  'web': Icons.language_rounded,
  'fitness': Icons.fitness_center_rounded,
  'sports': Icons.sports_basketball_rounded,
  'run': Icons.directions_run_rounded,
  'ethics': Icons.balance_rounded,
  'science': Icons.science_rounded,
  'biotech': Icons.biotech_rounded,
  'calc': Icons.calculate_rounded,
  'art': Icons.palette_rounded,
  'music': Icons.music_note_rounded,
  'theater': Icons.theater_comedy_rounded,
  'language': Icons.translate_rounded,
  'history': Icons.history_edu_rounded,
  'globe': Icons.public_rounded,
  'psychology': Icons.psychology_rounded,
  'engineering': Icons.engineering_rounded,
};

IconData? iconByKey(String? key) => key == null ? null : classIcons[key];

/// Auto icon, guessed from the subject name.
IconData iconForSubject(String subject) {
  final s = subject.toLowerCase();
  if (s.contains('database')) return Icons.storage_rounded;
  if (s.contains('data')) return Icons.account_tree_rounded;
  if (s.contains('mobile')) return Icons.phone_android_rounded;
  if (s.contains('web')) return Icons.language_rounded;
  if (s.contains('physical') || s.contains('pe ')) {
    return Icons.fitness_center_rounded;
  }
  if (s.contains('dance') || s.contains('music')) {
    return Icons.music_note_rounded;
  }
  if (s.contains('ethics')) return Icons.balance_rounded;
  if (s.contains('capstone')) return Icons.rocket_launch_rounded;
  if (s.contains('math') || s.contains('calcul')) {
    return Icons.calculate_rounded;
  }
  if (s.contains('science') || s.contains('chem') || s.contains('physics')) {
    return Icons.science_rounded;
  }
  if (s.contains('english') || s.contains('literature')) {
    return Icons.history_edu_rounded;
  }
  if (s.contains('art')) return Icons.palette_rounded;
  return Icons.menu_book_rounded;
}