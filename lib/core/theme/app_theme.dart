import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class AppTheme {
  static TextStyle heading(double size, {Color? color}) => GoogleFonts.jost(
    fontSize: size,
    fontWeight: FontWeight.w600,
    color: color ?? AppColors.title,
  );

  static TextStyle body(double size, {Color? color, FontWeight? weight}) =>
      GoogleFonts.mulish(
        fontSize: size,
        fontWeight: weight ?? FontWeight.w600,
        color: color ?? AppColors.body,
      );

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
  );
}
