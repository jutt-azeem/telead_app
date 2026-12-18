import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text.dart';

/// "Courses | Mentors" toggle (Screens 21 & 23).
class TabPills extends StatelessWidget {
  const TabPills({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 20),
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == selectedIndex ? AppColors.teal : AppColors.softBlue,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(labels[i],
                    style: AppText.heading.copyWith(
                        fontSize: 17,
                        color: i == selectedIndex
                            ? Colors.white
                            : AppColors.dark)),
              ),
            ),
          ),
        ],
      ],
    );
  }
}