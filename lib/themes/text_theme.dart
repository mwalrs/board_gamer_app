import 'package:flutter/material.dart';
import 'package:board_gamer_app/themes/colors.dart';

class BoardGameTextTheme {
  static const font = 'Archivo';

  static const TextStyle labelMedium = TextStyle(
    fontFamily: font,
    fontSize: 15,
    fontWeight: FontWeight.w800,
    height: 1.2,
    color: BoardGameColors.defaultText,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: font,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: BoardGameColors.defaultText,
  );

  static const TextStyle bodyMediumBold = TextStyle(
    fontFamily: font,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.5,
    color: BoardGameColors.defaultText,
  );

  static const TextStyle bodyMediumSemiBold = TextStyle(
    fontFamily: font,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.5,
    color: BoardGameColors.defaultText,
  );

  static const TextStyle bodyMediumMuted = TextStyle(
    fontFamily: font,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: BoardGameColors.muted,
  );

  static const TextStyle bodyMediumMutedBold = TextStyle(
    fontFamily: font,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.5,
    color: BoardGameColors.muted,
  );

  static const TextStyle bodyMediumAccent = TextStyle(
    fontFamily: font,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: BoardGameColors.accent700,
  );

  static const TextStyle bodyMediumAccentSemiBold = TextStyle(
    fontFamily: font,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.5,
    color: BoardGameColors.accent700,
  );

  static const TextStyle bodyMediumAccentBold = TextStyle(
    fontFamily: font,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.5,
    color: BoardGameColors.accent700,
  );

  static const TextStyle bodyMediumAccentDark = TextStyle(
    fontFamily: font,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: BoardGameColors.accent800,
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: font,
    fontSize: 34,
    fontWeight: FontWeight.w900,
    height: 1.08,
    letterSpacing: -0.68,
    color: BoardGameColors.defaultText,
  );

  static TextTheme customTextTheme() {
    return const TextTheme(
      labelMedium: labelMedium,
      bodyMedium: bodyMedium,
      titleLarge: titleLarge,
    );
  }
}

extension BoardGameTextThemeX on TextTheme {
  TextStyle get bodyMediumBold =>
      bodyMedium?.copyWith(fontWeight: FontWeight.w700) ??
      BoardGameTextTheme.bodyMediumBold;

  TextStyle get bodyMediumSemiBold =>
      bodyMedium?.copyWith(fontWeight: FontWeight.w600) ??
      BoardGameTextTheme.bodyMediumSemiBold;

  TextStyle get bodyMediumMuted =>
      bodyMedium?.copyWith(color: BoardGameColors.muted) ??
      BoardGameTextTheme.bodyMediumMuted;

  TextStyle get bodyMediumMutedBold =>
      bodyMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: BoardGameColors.muted,
      ) ??
      BoardGameTextTheme.bodyMediumMutedBold;

  TextStyle get bodyMediumAccent =>
      bodyMedium?.copyWith(color: BoardGameColors.accent700) ??
      BoardGameTextTheme.bodyMediumAccent;

  TextStyle get bodyMediumAccentSemiBold =>
      bodyMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: BoardGameColors.accent700,
      ) ??
      BoardGameTextTheme.bodyMediumAccentSemiBold;

  TextStyle get bodyMediumAccentBold =>
      bodyMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: BoardGameColors.accent700,
      ) ??
      BoardGameTextTheme.bodyMediumAccentBold;

  TextStyle get bodyMediumAccentDark =>
      bodyMedium?.copyWith(color: BoardGameColors.accent800) ??
      BoardGameTextTheme.bodyMediumAccentDark;
}
