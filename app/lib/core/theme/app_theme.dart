// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/material.dart';

/// Единая морская палитра Okean.market.
/// Синие оттенки используются для навигации и основных действий,
/// бирюзовый — для акцентов, светлый ледяной фон — для рабочих экранов.
/// Старые имена purple/blue оставлены как совместимые aliases.
abstract final class AppTheme {
  static const Color ocean = Color(0xFF087FA3);
  static const Color oceanDark = Color(0xFF07516D);
  static const Color oceanDeep = Color(0xFF073B55);
  static const Color oceanLight = Color(0xFFDDF3F7);
  static const Color oceanSoft = Color(0xFFF0F8FA);
  static const Color turquoise = Color(0xFF18A6A6);
  static const Color turquoiseLight = Color(0xFFDDF5F1);
  static const Color cyan = Color(0xFF31B8D2);
  static const Color orange = Color(0xFFFF8A3D);
  static const Color green = Color(0xFF16A36A);
  static const Color red = Color(0xFFDC2626);

  // Совместимость с существующими экранами, использующими прежние имена.
  static const Color purple = ocean;
  static const Color purpleDark = oceanDark;
  static const Color purpleDeep = oceanDeep;
  static const Color purpleLight = oceanLight;
  static const Color purpleSoft = oceanSoft;
  static const Color purpleAccent = cyan;
  static const Color pink = turquoise;

  static const Color navy = oceanDeep;
  static const Color blue = ocean;
  static const Color surface = Color(0xFFF3F8FA);
  static const Color text = Color(0xFF153343);
  static const Color muted = Color(0xFF66808D);
  static const Color stroke = Color(0x1A07516D);

  static const double cardRadius = 24;
  static const double fieldRadius = 16;

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF064B68), Color(0xFF087FA3), Color(0xFF19A6B7)],
  );

  static const LinearGradient promoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF073B55), Color(0xFF087FA3), Color(0xFF18A6A6)],
  );

  static List<BoxShadow> get cardShadow => const [
    BoxShadow(color: Color(0x1407516D), blurRadius: 24, offset: Offset(0, 8)),
  ];

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: ocean,
      brightness: Brightness.light,
      primary: ocean,
      onPrimary: Colors.white,
      primaryContainer: oceanLight,
      onPrimaryContainer: oceanDeep,
      secondary: turquoise,
      onSecondary: Colors.white,
      surface: Colors.white,
      onSurface: text,
      error: red,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: surface,
      splashFactory: InkSparkle.splashFactory,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: text, displayColor: text),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: oceanDark,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w900,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: stroke),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: const TextStyle(color: muted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
          borderSide: const BorderSide(color: stroke),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
          borderSide: const BorderSide(color: ocean, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          backgroundColor: ocean,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(fieldRadius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          foregroundColor: oceanDark,
          side: const BorderSide(color: Color(0x40087FA3)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(fieldRadius),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: oceanDark,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: Colors.white,
        selectedColor: ocean,
        disabledColor: oceanLight,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
        side: const BorderSide(color: stroke),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        elevation: 0,
        height: 68,
        indicatorColor: oceanLight,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w900
                : FontWeight.w600,
            color: states.contains(WidgetState.selected) ? oceanDark : muted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? oceanDark : muted,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: oceanDeep,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dividerTheme: const DividerThemeData(color: stroke, thickness: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: ocean),
      tabBarTheme: const TabBarThemeData(
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        indicatorColor: Colors.white,
        dividerColor: Colors.transparent,
        labelStyle: TextStyle(fontWeight: FontWeight.w800),
      ),
    );
  }
}
