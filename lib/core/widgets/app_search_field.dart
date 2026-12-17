import 'package:flutter/material.dart';
import '../constants/course_colors.dart';
import '../constants/app_text_styles.dart';

/// Rounded white search box with a blue action button (filter or search icon).
class AppSearchField extends StatelessWidget {
  final String hint;
  final TextEditingController? controller;
  final bool readOnly;
  final bool autofocus;
  final bool showLeadingIcon;
  final IconData trailingIcon;
  final VoidCallback? onTap;
  final VoidCallback? onTrailingTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const AppSearchField({
    super.key,
    this.hint = 'Search for..',
    this.controller,
    this.readOnly = false,
    this.autofocus = false,
    this.showLeadingIcon = true,
    this.trailingIcon = Icons.search,
    this.onTap,
    this.onTrailingTap,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 12, offset: Offset(0, 4))],
      ),
      child: Row(children: [
        if (showLeadingIcon) ...[
          const Icon(Icons.search, color: AppColors.navy),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: TextField(
            controller: controller,
            readOnly: readOnly,
            autofocus: autofocus,
            onTap: onTap,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            style: AppTextStyles.body,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTextStyles.body.copyWith(color: AppColors.lightGrey, fontSize: 16),
              border: InputBorder.none,
              isDense: true,
            ),
          ),
        ),
        GestureDetector(
          onTap: onTrailingTap,
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: AppColors.primaryBlue, borderRadius: BorderRadius.circular(14)),
            child: Icon(trailingIcon, color: Colors.white),
          ),
        ),
      ]),
    );
  }
}