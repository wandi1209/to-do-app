import 'package:flutter/material.dart';

/// Monochrome palette — black, grey, white only. No accent hue anywhere.
abstract final class AppColors {
  static const ink = Color(0xFF111111);
  static const graphite = Color(0xFF5C5C5C);
  static const ash = Color(0xFF9A9A9A);
  static const mist = Color(0xFFE6E6E6);

  /// Input fill. Light enough to stay out of the way, dark enough that a
  /// field reads as a field without needing a border.
  static const fog = Color(0xFFF4F4F4);
  static const paper = Color(0xFFFFFFFF);
}

ThemeData buildAppTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.ink,
    onPrimary: AppColors.paper,
    secondary: AppColors.graphite,
    onSecondary: AppColors.paper,
    surface: AppColors.paper,
    onSurface: AppColors.ink,
    surfaceContainerHighest: AppColors.mist,
    onSurfaceVariant: AppColors.graphite,
    outline: AppColors.mist,
    outlineVariant: AppColors.mist,
    error: AppColors.ink,
    onError: AppColors.paper,
  );

  final base = ThemeData(colorScheme: scheme, useMaterial3: true);

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.paper,
    dividerTheme: const DividerThemeData(
      color: AppColors.mist,
      thickness: 1,
      space: 1,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.paper,
      foregroundColor: AppColors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: AppColors.ink,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
    ),
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    inputDecorationTheme: InputDecorationTheme(
      // Filled rather than underlined: a bare underline reads as an unfinished
      // form, and leaves the caret floating with nothing around it.
      filled: true,
      fillColor: AppColors.fog,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      hintStyle: const TextStyle(color: AppColors.ash),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.ink, width: 1.5),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      side: const BorderSide(color: AppColors.ash, width: 1.5),
      shape: const CircleBorder(),
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.ink
            : Colors.transparent,
      ),
      checkColor: const WidgetStatePropertyAll(AppColors.paper),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.ink,
        foregroundColor: AppColors.paper,
        disabledBackgroundColor: AppColors.mist,
        disabledForegroundColor: AppColors.ash,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.ink,
      contentTextStyle: TextStyle(color: AppColors.paper),
      behavior: SnackBarBehavior.floating,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.ink,
      linearTrackColor: AppColors.mist,
      circularTrackColor: AppColors.mist,
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: AppColors.ink,
      unselectedLabelColor: AppColors.ash,
      indicatorColor: AppColors.ink,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: AppColors.mist,
      overlayColor: WidgetStatePropertyAll(Colors.transparent),
      labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      unselectedLabelStyle:
          TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
      labelPadding: EdgeInsets.symmetric(horizontal: 14),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.paper,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: AppColors.mist,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 24),
      minLeadingWidth: 0,
      horizontalTitleGap: 16,
      titleTextStyle: TextStyle(fontSize: 15, color: AppColors.ink),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.ink,
      foregroundColor: AppColors.paper,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: CircleBorder(),
    ),
    bottomAppBarTheme: const BottomAppBarThemeData(
      color: AppColors.paper,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      shadowColor: AppColors.ash,
      height: 66,
      padding: EdgeInsets.zero,
    ),
    iconTheme: const IconThemeData(color: AppColors.ink),
    splashFactory: InkSparkle.splashFactory,
  );
}
