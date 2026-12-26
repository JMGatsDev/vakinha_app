import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'constants.dart';

sealed class AppTheme {
  static OutlineInputBorder _inputBorder(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppStyles.radius),
        borderSide: BorderSide(color: color, width: width),
      );

  static ThemeData themeData = ThemeData(
    fontFamily: MyTextStyles.font,
    scaffoldBackgroundColor: ColorsApp.dark,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: Colors.white),
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    primaryColor: ColorsApp.primary,
    colorScheme: ColorScheme.fromSeed(
        seedColor: ColorsApp.primary,
        brightness: Brightness.dark,
        primary: ColorsApp.primary,
        onPrimary: Colors.white,
        secondary: ColorsApp.secondary,
        surface: ColorsApp.surface,
        onSurface: ColorsApp.text,
        error: ColorsApp.dangerText),
    elevatedButtonTheme:
        ElevatedButtonThemeData(style: AppStyles.primaryButton),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: ColorsApp.price,
        textStyle: MyTextStyles.textBold.copyWith(fontSize: 15),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: ColorsApp.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: ColorsApp.glassBorder),
      ),
      titleTextStyle: MyTextStyles.textExtraBold
          .copyWith(fontSize: 18, color: ColorsApp.text),
      contentTextStyle: MyTextStyles.textSubtitle,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: ColorsApp.price,
      selectionHandleColor: ColorsApp.price,
    ),
    inputDecorationTheme: InputDecorationTheme(
      fillColor: Colors.white.withValues(alpha: 0.1),
      filled: true,
      contentPadding: const EdgeInsets.all(16),
      border: _inputBorder(ColorsApp.glassBorder),
      enabledBorder: _inputBorder(ColorsApp.glassBorder),
      focusedBorder: _inputBorder(ColorsApp.price, 2),
      errorBorder: _inputBorder(ColorsApp.dangerText),
      focusedErrorBorder: _inputBorder(ColorsApp.dangerText, 2),
      prefixIconColor: ColorsApp.textMuted,
      suffixIconColor: ColorsApp.textMuted,
      labelStyle: MyTextStyles.textRegular.copyWith(color: ColorsApp.textMuted),
      errorStyle: MyTextStyles.textMedium.copyWith(color: ColorsApp.dangerText),
    ),
  );
}
