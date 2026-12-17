import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'course_colors.dart';
/// Text styles: Jost for headings, Mulish for body (as in the UI Kit).
class AppTextStyles {
  static TextStyle get heading => GoogleFonts.jost(
      fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.navy);

  static TextStyle get sectionTitle => GoogleFonts.jost(
      fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.navy);

  static TextStyle get cardTitle => GoogleFonts.jost(
      fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.navy);

  static TextStyle get price => GoogleFonts.jost(
      fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.primaryBlue);

  static TextStyle get oldPrice => GoogleFonts.mulish(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: AppColors.lightGrey,
      decoration: TextDecoration.lineThrough);

  static TextStyle get seeAll => GoogleFonts.mulish(
      fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primaryBlue);

  static TextStyle get body => GoogleFonts.mulish(
      fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.grey);

  static TextStyle get small => GoogleFonts.mulish(
      fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navy);

  static TextStyle get courseCategory => GoogleFonts.mulish(
      fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.orange);
}