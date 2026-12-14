import 'package:board_gamer_app/themes/colors.dart';
import 'package:flutter/material.dart';

class BoardGameSnackbarTheme {
  static SnackBarThemeData snackBarThemeData() {
    return SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: BoardGameColors.accent500,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
      insetPadding: const EdgeInsets.all(20.0),
      contentTextStyle: const TextStyle(
        fontFamily: 'Archivo',
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: BoardGameColors.buttonLabel,
      ),
    );
  }
}
