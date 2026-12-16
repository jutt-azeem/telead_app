import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../theme/app_theme.dart';

class CongratsDialog extends StatefulWidget {
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback onDone;

  const CongratsDialog({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.onDone,
  });

  static Future<void> show(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String message,
        required VoidCallback onDone,
      }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => CongratsDialog(
        icon: icon,
        title: title,
        message: message,
        onDone: onDone,
      ),
    );
  }

  @override
  State<CongratsDialog> createState() => _CongratsDialogState();
}

class _CongratsDialogState extends State<CongratsDialog> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onDone();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 40, 32, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F1FF),
                shape: BoxShape.circle,
              ),
              child: Icon(widget.icon, size: 64, color: AppColors.primary),
            ),
            const SizedBox(height: 24),
            Text(widget.title,
                textAlign: TextAlign.center,
                style: AppTheme.heading(24, color: AppColors.primary)),
            const SizedBox(height: 12),
            Text(widget.message,
                textAlign: TextAlign.center, style: AppTheme.body(16)),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}