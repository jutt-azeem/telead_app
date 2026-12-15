import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/arrow_button.dart';
import '../auth/lets_you_in_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  final _pages = const [
    _OnbData(Icons.cast_for_education, 'Online Learning',
        'We Provide Classes Online Classes and Pre Recorded Leactures.!'),
    _OnbData(Icons.schedule, 'Learn from Anytime',
        'Booked or Same the Lectures for Future'),
    _OnbData(Icons.workspace_premium, 'Get Online Certificate',
        'Analyse your scores and Track your results'),
  ];

  void _goNext() {
    if (_index == _pages.length - 1) {
      _finish();
    } else {
      _controller.nextPage(
          duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
  }

  void _finish() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LetsYouInScreen()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _pages.length - 1;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _finish,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12, top: 8),
                  child: Text('Skip', style: AppTheme.heading(18)),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => _OnbPage(data: _pages[i]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Row(
                children: [
                  Row(
                    children: List.generate(_pages.length, (i) {
                      final active = i == _index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.only(right: 10),
                        width: active ? 40 : 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.primary
                              : AppColors.dotInactive,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      );
                    }),
                  ),
                  const Spacer(),
                  if (isLast)
                    SizedBox(
                      width: 200,
                      child: ArrowButton(text: 'Get Started', onTap: _goNext),
                    )
                  else
                    GestureDetector(
                      onTap: _goNext,
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.25),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.arrow_forward,
                            color: AppColors.white, size: 30),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnbData {
  final IconData icon;
  final String title, subtitle;
  const _OnbData(this.icon, this.title, this.subtitle);
}

class _OnbPage extends StatelessWidget {
  final _OnbData data;
  const _OnbPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Icon(data.icon, size: 140, color: AppColors.primary),
            ),
          ),
          const SizedBox(height: 24),
          Text(data.title,
              textAlign: TextAlign.center, style: AppTheme.heading(30)),
          const SizedBox(height: 14),
          Text(data.subtitle,
              textAlign: TextAlign.center, style: AppTheme.body(18)),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}