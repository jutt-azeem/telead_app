import 'package:flutter/material.dart';
import '../constants/course_colors.dart';

/// "Today's Special" swipeable banner with dot indicator.
class PromoBanner extends StatefulWidget {
  const PromoBanner({super.key});

  @override
  State<PromoBanner> createState() => _PromoBannerState();
}

class _PromoBannerState extends State<PromoBanner> {
  static const _count = 5;
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      child: Stack(children: [
        PageView.builder(
          controller: _controller,
          itemCount: _count,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (_, __) => Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: AppColors.primaryBlue, borderRadius: BorderRadius.circular(28)),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('25% OFF*', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
              SizedBox(height: 4),
              Text('Today\u2019s Special', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700)),
              SizedBox(height: 10),
              Text('Get a Discount for Every\nCourse Order only Valid for\nToday.!',
                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
        Positioned(
          bottom: 12,
          left: 0,
          right: 0,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(_count, (i) {
            final active = i == _index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: active ? 36 : 10,
              height: 10,
              decoration: BoxDecoration(
                color: active ? AppColors.star : const Color(0x55FFFFFF),
                borderRadius: BorderRadius.circular(5),
              ),
            );
          })),
        ),
      ]),
    );
  }
}
