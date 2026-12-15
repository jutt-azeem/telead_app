import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../theme/app_theme.dart';

class ArrowButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final bool center;
  final bool loading;
  const ArrowButton({
    super.key,
    required this.text,
    required this.onTap,
    this.center = false,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: Container(
        height: 60,
        padding: const EdgeInsets.only(left: 30, right: 6),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            if (center) const SizedBox(width: 48),
            Expanded(
              child: Text(
                text,
                textAlign: center ? TextAlign.center : TextAlign.start,
                style: AppTheme.heading(18, color: AppColors.white),
              ),
            ),
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                  color: AppColors.white, shape: BoxShape.circle),
              child: loading
                  ? const Padding(
                padding: EdgeInsets.all(13),
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
                  : const Icon(Icons.arrow_forward,
                  color: AppColors.primary, size: 26),
            ),
          ],
        ),
      ),
    );
  }
}