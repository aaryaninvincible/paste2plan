import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';
import '../core/widgets/glass_card.dart';
import '../core/widgets/glowing_button.dart';
import 'main_navigation_wrapper.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _pages = [
    {
      "icon": Icons.content_paste_rounded,
      "title": "Paste Any Text Routine",
      "subtitle": "Copy your ChatGPT, Gemini, or Notion schedule and paste it straight into Paste2Plan.",
      "gradient": AppColors.primaryGradient,
    },
    {
      "icon": Icons.alarm_on_rounded,
      "title": "1-Click Alarms & Reminders",
      "subtitle": "Instantly generates exact alarms, customized ringtones for Gym/Study, and rich actionable notifications.",
      "gradient": AppColors.accentGradient,
    },
    {
      "icon": Icons.widgets_rounded,
      "title": "Live Widgets & Habit Streaks",
      "subtitle": "Always know your next task with Android Home Screen widgets and earn XP as you complete daily routines.",
      "gradient": AppColors.flameGradient,
    },
  ];

  void _onNext() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigationWrapper()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            children: [
              // Skip Button
              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const MainNavigationWrapper()),
                    );
                  },
                  child: Text(
                    "Skip",
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondaryDark,
                    ),
                  ),
                ),
              ),

              // Page View
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (idx) => setState(() => _currentPage = idx),
                  itemBuilder: (context, index) {
                    final item = _pages[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Glass Icon Card
                        GlassCard(
                          borderRadius: 36,
                          padding: const EdgeInsets.all(36),
                          borderColor: AppColors.primary.withOpacity(0.4),
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: item['gradient'] as Gradient,
                            ),
                            child: Icon(
                              item['icon'] as IconData,
                              size: 52,
                              color: Colors.white,
                            ),
                          ),
                        ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),

                        const SizedBox(height: 40),

                        // Title
                        Text(
                          item['title'] as String,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.outfit(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ).animate().fadeIn().slideY(begin: 0.2, end: 0),

                        const SizedBox(height: 16),

                        // Subtitle
                        Text(
                          item['subtitle'] as String,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            height: 1.5,
                            color: AppColors.textSecondaryDark,
                          ),
                        ).animate().fadeIn(delay: 200.ms),
                      ],
                    );
                  },
                ),
              ),

              // Page Indicators & Next Button
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index ? AppColors.primary : AppColors.darkCard,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Action Button
              GlowingButton(
                text: _currentPage == _pages.length - 1 ? "Get Started" : "Continue",
                icon: _currentPage == _pages.length - 1 ? Icons.rocket_launch_rounded : Icons.arrow_forward_rounded,
                onPressed: _onNext,
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
