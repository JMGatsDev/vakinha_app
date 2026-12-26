import 'package:flutter/material.dart';

sealed class ColorsApp {
  static const primary = Color(0XFF007D21);
  static const secondary = Color(0xFFF88B0C);
  static const dark = Color(0xFF140E0E);
  static const surface = Color(0xFF2A1F1A);
  static const text = Colors.white;
  static const textMuted = Color(0xFFD9CEC6);
  static const price = Color(0xFFFFC46B);
  static const danger = Color(0xFFB3261E);

  /// Vermelho legível sobre o fundo escuro.
  static const dangerText = Color(0xFFFFB4AB);
  static const glassBorder = Color(0x40FFFFFF);
}

sealed class AppStyles {
  static const radius = 16.0;

  static final primaryButton = ElevatedButton.styleFrom(
      elevation: 0,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      backgroundColor: ColorsApp.primary,
      foregroundColor: Colors.white,
      textStyle: MyTextStyles.textButtonLabel);
}

sealed class MyTextStyles {
  static const String font = 'mplus1';
  static const textRegular = TextStyle(
    fontWeight: FontWeight.normal,
    fontFamily: font,
    letterSpacing: 0,
  );
  static const textMedium = TextStyle(
    fontWeight: FontWeight.w500,
    fontFamily: font,
    letterSpacing: 0,
  );
  static const textBold = TextStyle(
    fontWeight: FontWeight.bold,
    fontFamily: font,
    letterSpacing: 0,
  );
  static const textExtraBold = TextStyle(
    fontWeight: FontWeight.w800,
    fontFamily: font,
    letterSpacing: 0,
  );

  static final textButtonLabel = textBold.copyWith(fontSize: 16);
  static final textTitle =
      textExtraBold.copyWith(fontSize: 24, color: ColorsApp.text);
  static final textSubtitle =
      textRegular.copyWith(fontSize: 15, color: ColorsApp.textMuted);
}
