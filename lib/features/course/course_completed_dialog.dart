import 'package:flutter/material.dart';

/// Screen 42. [onWriteReview] mein apni Write Review screen (33) kholein.
Future<void> showCourseCompletedDialog(
    BuildContext context, {
      required ValueChanged<int> onWriteReview,
    }) {
  int rating = 4;
  return showDialog(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: const Color(0xFFF6F9FF),
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(
            height: 130,
            width: 220,
            child: Stack(alignment: Alignment.center, children: [
              Icon(Icons.headphones, size: 110),
              Icon(Icons.school, size: 46),
              Positioned(
                  top: 0, right: 20,
                  child: Icon(Icons.star, size: 18, color: Color(0xFFFFC107))),
              Positioned(
                  left: 10, top: 60,
                  child: Icon(Icons.star, size: 18, color: Colors.red)),
              Positioned(
                  left: 30, top: 15,
                  child: Icon(Icons.circle, size: 12, color: Colors.orange)),
              Positioned(
                  right: 8, bottom: 30,
                  child: Icon(Icons.change_history,
                      size: 16, color: Color(0xFF167F71))),
            ]),
          ),
          const SizedBox(height: 16),
          const Text('Course Completed',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF202244))),
          const SizedBox(height: 10),
          const Text('Complete your Course. Please Write a Review',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF545454))),
          const SizedBox(height: 12),
          StatefulBuilder(
            builder: (_, setStars) => FittedBox(
              child: Row(
                children: List.generate(
                  5,
                      (i) => IconButton(
                    onPressed: () => setStars(() => rating = i + 1),
                    icon: Icon(Icons.star,
                        color: i < rating
                            ? const Color(0xFFFF9C07)
                            : const Color(0xFFB4BDC4)),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0961F6),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(56),
              padding: const EdgeInsets.only(left: 24, right: 8),
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              onWriteReview(rating);
            },
            child: const Row(children: [
              Expanded(
                  child: Text('Write a Review',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 17))),
              CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.arrow_forward, color: Color(0xFF0961F6))),
            ]),
          ),
        ]),
      ),
    ),
  );
}