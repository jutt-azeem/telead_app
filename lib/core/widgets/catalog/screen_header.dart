import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text.dart';

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 20),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.maybePop(context),
            child: const Icon(Icons.arrow_back, color: AppColors.dark, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(title,
                style: AppText.heading.copyWith(fontSize: 22),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}