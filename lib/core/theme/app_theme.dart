import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_tokens.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ThemeData get light => _make(Brightness.light, KraftColors.light);
  static ThemeData get dark => _make(Brightness.dark, KraftColors.dark);

  static ThemeData _make(Brightness brightness, KraftColors c) {
    final scheme = ColorScheme.fromSeed(
      seedColor: c.moss,
      brightness: brightness,
    ).copyWith(
      primary: c.moss,
      onPrimary: c.paperRaised,
      secondary: c.ochre,
      onSecondary: c.paperRaised,
      surface: c.paper,
      onSurface: c.ink,
      error: c.rust,
      onError: c.paperRaised,
      outline: c.ruleStrong,
      outlineVariant: c.rule,
    );

    final textTheme = TextTheme(
      displayLarge: AppTypography.display,
      displayMedium: AppTypography.h1,
      headlineLarge: AppTypography.h1,
      headlineMedium: AppTypography.h2,
      titleLarge: AppTypography.title,
      titleMedium: AppTypography.title,
      bodyLarge: AppTypography.body,
      bodyMedium: AppTypography.body,
      bodySmall: AppTypography.caption,
      labelLarge: AppTypography.label,
      labelMedium: AppTypography.label,
      labelSmall: AppTypography.caption,
    ).apply(bodyColor: c.ink, displayColor: c.ink);

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTokens.radiusSm),
      borderSide: BorderSide(color: c.rule, width: 1.5),
    );

    return ThemeData(
      brightness: brightness,
      useMaterial3: true,
      scaffoldBackgroundColor: c.paper,
      canvasColor: c.paper,
      colorScheme: scheme,
      extensions: [c],
      textTheme: textTheme,
      iconTheme: IconThemeData(color: c.ink, size: 24),
      appBarTheme: AppBarTheme(
        backgroundColor: c.paper,
        foregroundColor: c.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.h2.copyWith(color: c.ink),
        iconTheme: IconThemeData(color: c.ink, size: 24),
      ),
      dividerTheme: DividerThemeData(color: c.rule, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: c.paperRaised,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space12,
          vertical: AppTokens.space12,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        disabledBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: c.rule.withValues(alpha: 0.5)),
        ),
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: c.moss, width: 2),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: c.rust, width: 2),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: c.rust, width: 2),
        ),
        labelStyle: AppTypography.body.copyWith(color: c.inkSoft),
        hintStyle: AppTypography.body.copyWith(color: c.inkMuted),
        errorStyle: AppTypography.caption.copyWith(color: c.rust),
        helperStyle: AppTypography.caption.copyWith(color: c.inkMuted),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.ink,
        contentTextStyle: AppTypography.body.copyWith(color: c.paperRaised),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.paperRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: AppTypography.h2.copyWith(color: c.ink),
        contentTextStyle: AppTypography.body.copyWith(color: c.inkSoft),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          side: BorderSide(color: c.rule),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.paperRaised,
        selectedColor: c.kraft,
        side: BorderSide(color: c.ruleStrong),
        labelStyle: AppTypography.body.copyWith(color: c.ink),
        secondaryLabelStyle: AppTypography.body.copyWith(color: c.ink),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.moss,
        selectionColor: c.mossSoft,
        selectionHandleColor: c.moss,
      ),
    );
  }
}
