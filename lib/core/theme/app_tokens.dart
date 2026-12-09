import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Spacing, radius, elevation and motion tokens from master §8.2.
abstract final class AppTokens {
  static const space4 = 4.0;
  static const space8 = 8.0;
  static const space12 = 12.0;
  static const space16 = 16.0;
  static const space24 = 24.0;
  static const space32 = 32.0;
  static const space48 = 48.0;

  static const radiusXs = 2.0;
  static const radiusSm = 4.0;
  static const radiusMd = 8.0;
  static const radiusLg = 12.0;

  static const durationFast = Duration(milliseconds: 120);
  static const durationBase = Duration(milliseconds: 180);
  static const durationSlow = Duration(milliseconds: 240);

  static const curveEnter = Curves.easeOutCubic;
  static const curveExit = Curves.easeInCubic;

  static const hardShadow = BoxShadow(
    offset: Offset(2, 2),
    blurRadius: 0,
    color: AppColors.ink,
  );
}
