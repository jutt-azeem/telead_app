import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../theme/app_theme.dart';

class AppTextField extends StatelessWidget {
  final String hint;
  final IconData? icon;
  final TextEditingController? controller;
  final bool obscure;
  final Widget? suffix;
  final bool readOnly;
  final VoidCallback? onTap;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const AppTextField({
    super.key,
    required this.hint,
    this.icon,
    this.controller,
    this.obscure = false,
    this.suffix,
    this.readOnly = false,
    this.onTap,
    this.keyboardType,
    this.validator,
  });

  OutlineInputBorder _border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(20),
    borderSide: BorderSide(color: color, width: width),
  );

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      readOnly: readOnly,
      onTap: onTap,
      keyboardType: keyboardType,
      validator: validator,
      style: AppTheme.body(16, color: AppColors.title),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTheme.body(16),
        prefixIcon: icon == null ? null : Icon(icon, color: AppColors.body),
        suffixIcon: suffix,
        filled: true,
        fillColor: AppColors.white,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        border: _border(Colors.transparent, 0),
        enabledBorder: _border(Colors.transparent, 0),
        focusedBorder: _border(AppColors.primary, 1.5),
        errorBorder: _border(Colors.red, 1),
        focusedErrorBorder: _border(Colors.red, 1.5),
      ),
    );
  }
}