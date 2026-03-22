import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:focus_flow_flutter/core/theme/app_palette.dart';

class AppTheme {
  static _border([Color color = AppPalette.surfaceDark]) => OutlineInputBorder(
        borderSide: BorderSide(
          color: color,
          width: 3,
        ),
        borderRadius: BorderRadius.circular(10),
      );

  static final darkThemeMode = ThemeData.dark().copyWith(
    scaffoldBackgroundColor: AppPalette.backgroundDark,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppPalette.backgroundDark,
    ),
    chipTheme: const ChipThemeData(
      color: WidgetStatePropertyAll(
        AppPalette.backgroundDark,
      ),
      side: BorderSide.none,
    ),
    inputDecorationTheme: InputDecorationTheme(
      contentPadding: const EdgeInsets.all(27),
      border: _border(),
      enabledBorder: _border(),
      focusedBorder: _border(AppPalette.primary),
      errorBorder: _border(AppPalette.error),
    ),
    textTheme: GoogleFonts.plusJakartaSansTextTheme().apply(
      bodyColor: AppPalette.white,
      displayColor: AppPalette.white,
    ),
    colorScheme: ColorScheme.dark(
      surface: AppPalette.backgroundDark,
      primary: AppPalette.primary,
    ),
  );
}
