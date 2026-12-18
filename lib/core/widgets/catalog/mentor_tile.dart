import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text.dart';
import '../../models/catalog/mentor.dart';

class MentorTile extends StatelessWidget {
  const MentorTile({super.key, required this.mentor, this.onTap});
  final Mentor mentor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.softBlue)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 33,
              backgroundColor: Colors.black,
              backgroundImage: mentor.avatarUrl.isEmpty
                  ? null
                  : CachedNetworkImageProvider(mentor.avatarUrl),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(mentor.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.heading.copyWith(fontSize: 19)),
                  const SizedBox(height: 4),
                  Text(mentor.title,
                      style: AppText.body.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.bodyGrey)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}