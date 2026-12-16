import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CongratsDialog {
  static void show(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String message,
        required VoidCallback onDone,
        String image = 'assets/images/congrats_user.png',
      }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _CongratsBody(
        icon: icon,
        title: title,
        message: message,
        image: image,
        onDone: onDone,
      ),
    );
  }
}

class _CongratsBody extends StatefulWidget {
  final IconData icon;
  final String title;
  final String message;
  final String image;
  final VoidCallback onDone;

  const _CongratsBody({
    required this.icon,
    required this.title,
    required this.message,
    required this.image,
    required this.onDone,
  });

  @override
  State<_CongratsBody> createState() => _CongratsBodyState();
}

class _CongratsBodyState extends State<_CongratsBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onDone();
    });
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF202244);
    return Dialog(
      backgroundColor: const Color(0xFFF5F9FF),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
      child: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                widget.image,
                height: 180,
                errorBuilder: (_, __, ___) =>
                    Icon(widget.icon, size: 100, color: navy),
              ),
              const SizedBox(height: 24),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: AppTheme.heading(24).copyWith(color: navy),
              ),
              const SizedBox(height: 12),
              Text(
                widget.message,
                textAlign: TextAlign.center,
                style: AppTheme.body(14).copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 24),
              RotationTransition(
                turns: _spin,
                child: const CustomPaint(
                  size: Size(40, 40),
                  painter: _TickPainter(navy),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Design wala lakeeron wala spinner
class _TickPainter extends CustomPainter {
  final Color color;
  const _TickPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    for (var i = 0; i < 10; i++) {
      final angle = i * math.pi / 5;
      final dir = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + dir * (r * 0.5),
        center + dir * r,
        Paint()
          ..color = color.withOpacity(0.3 + 0.07 * i)
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_TickPainter old) => old.color != color;
}