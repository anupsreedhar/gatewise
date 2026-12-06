import 'package:flutter/material.dart';

abstract final class AppTypography {
  static const family = 'Inter';

  static const textTheme = TextTheme(
    headlineSmall: TextStyle(fontFamily: family, fontWeight: FontWeight.w700),
    titleLarge: TextStyle(fontFamily: family, fontWeight: FontWeight.w700),
    titleMedium: TextStyle(fontFamily: family, fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(fontFamily: family, fontWeight: FontWeight.w400),
    bodyMedium: TextStyle(fontFamily: family, fontWeight: FontWeight.w400),
    labelLarge: TextStyle(fontFamily: family, fontWeight: FontWeight.w600),
  );
}
