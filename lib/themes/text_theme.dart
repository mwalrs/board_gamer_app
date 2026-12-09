import 'package:flutter/material.dart';
import 'package:board_gamer_app/themes/colors.dart';

class BoardGameTextTheme {
  static TextTheme customTextTheme() {
    const font = 'Archivo';
    return const TextTheme(
      labelSmall: TextStyle(
        fontFamily: font,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: BoardGameColors.defaultText,
      ),
      labelMedium: TextStyle(
        fontFamily: font,
        fontSize: 15,
        fontWeight: FontWeight.w800,
        height: 1.2,
        color: BoardGameColors.defaultText,
      ),
      bodyMedium: TextStyle(
        fontFamily: font,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: BoardGameColors.defaultText,
      ),
      titleLarge: TextStyle(
        fontFamily: font,
        fontSize: 34,
        fontWeight: FontWeight.w900,
        height: 1.08,
        letterSpacing: -0.68,
        color: BoardGameColors.defaultText,
      ),
    );
  }
}

extension BoardGameTextThemeX on TextTheme {
  TextStyle get _baseBodyMedium =>
      bodyMedium ??
      const TextStyle(
        fontFamily: 'Archivo',
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: BoardGameColors.defaultText,
      );

  TextStyle get bodyMediumBold =>
      _baseBodyMedium.copyWith(fontWeight: FontWeight.w700);

  TextStyle get bodyMediumSemiBold =>
      _baseBodyMedium.copyWith(fontWeight: FontWeight.w600);

  TextStyle get bodyMediumMuted =>
      _baseBodyMedium.copyWith(color: BoardGameColors.muted);

  TextStyle get bodyMediumMutedBold => _baseBodyMedium.copyWith(
        fontWeight: FontWeight.w700,
        color: BoardGameColors.muted,
      );

  TextStyle get bodyMediumAccent =>
      _baseBodyMedium.copyWith(color: BoardGameColors.accent700);

  TextStyle get bodyMediumAccentSemiBold => _baseBodyMedium.copyWith(
        fontWeight: FontWeight.w600,
        color: BoardGameColors.accent700,
      );

  TextStyle get bodyMediumAccentBold => _baseBodyMedium.copyWith(
        fontWeight: FontWeight.w700,
        color: BoardGameColors.accent700,
      );

  TextStyle get bodyMediumAccentDark =>
      _baseBodyMedium.copyWith(color: BoardGameColors.accent800);
}
