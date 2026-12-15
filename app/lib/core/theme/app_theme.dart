// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/material.dart';

/// Единая морская палитра Okean.market.
/// Синие оттенки используются для навигации и основных действий,
/// бирюзовый — для акцентов, светлый ледяной фон — для рабочих экранов.
/// Старые имена purple/blue оставлены как совместимые aliases.
abstract final class AppTheme {
  static const Color ocean = Color(0xFF006D79);
  static const Color oceanDark = Color(0xFF10374B);
  static const Color oceanDeep = Color(0xFF092B40);
  static const Color oceanLight = Color(0xFFCFF5E9);
  static const Color oceanSoft = Color(0xFFF2F7F7);
  static const Color turquoise = Color(0xFF008272);
  static const Color turquoiseLight = Color(0xFFDDF5F1);
  static const Color cyan = Color(0xFF31B8D2);
  static const Color orange = Color(0xFFFF8A3D);
  static const Color green = Color(0xFF087455);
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
  static const Color surface = Color(0xFFF4F7F8);
  static const Color text = Color(0xFF112F41);
  static const Color muted = Color(0xFF546C78);
  static const Color stroke = Color(0x1A10374B);

  static const double cardRadius = 18;
  static const double fieldRadius = 16;

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF092B40), Color(0xFF006D79), Color(0xFF006D79)],
  );

  static const LinearGradient promoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF092B40), Color(0xFF006D79), Color(0xFF008272)],
  );

  static List<BoxShadow> get cardShadow => const [
    BoxShadow(color: Color(0x1410374B), blurRadius: 24, offset: Offset(0, 8)),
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
          side: const BorderSide(color: Color(0x40006D79)),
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
        height: 72,
        indicatorColor: oceanDeep,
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
            color: states.contains(WidgetState.selected) ? Colors.white : muted,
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
