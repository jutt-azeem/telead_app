import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppText {
  static TextStyle get heading =>
      GoogleFonts.jost(fontWeight: FontWeight.w600, color: AppColors.dark);

  static TextStyle get body => GoogleFonts.mulish(color: AppColors.dark);
}