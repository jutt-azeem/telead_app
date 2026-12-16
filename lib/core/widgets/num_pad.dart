import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../theme/app_theme.dart';

class NumPad extends StatelessWidget {
  final void Function(String digit) onDigit;
  final VoidCallback onBackspace;

  const NumPad({super.key, required this.onDigit, required this.onBackspace});

  Widget _key(Widget child, VoidCallback? onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(height: 68, child: Center(child: child)),
      ),
    );
  }

  Widget _digit(String d) => _key(
    Text(d, style: AppTheme.heading(26, color: AppColors.body)),
        () => onDigit(d),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(children: [_digit('1'), _digit('2'), _digit('3')]),
        Row(children: [_digit('4'), _digit('5'), _digit('6')]),
        Row(children: [_digit('7'), _digit('8'), _digit('9')]),
        Row(children: [
          _key(Text('*', style: AppTheme.heading(26, color: AppColors.body)),
              null),
          _digit('0'),
          _key(
            const Icon(Icons.backspace_outlined,
                color: AppColors.title, size: 28),
            onBackspace,
          ),
        ]),
      ],
    );
  }
}