import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';
import '../core/widgets/glass_card.dart';
import '../core/widgets/glowing_button.dart';
import '../providers/ai_prompts_provider.dart';
import '../providers/plan_state_provider.dart';

class AIPlannerScreen extends ConsumerStatefulWidget {
  const AIPlannerScreen({super.key});

  @override
  ConsumerState<AIPlannerScreen> createState() => _AIPlannerScreenState();
}

class _AIPlannerScreenState extends ConsumerState<AIPlannerScreen> {
  final TextEditingController _promptDetailsController = TextEditingController();
  String _selectedGoalType = "Study Routine";

  final List<Map<String, dynamic>> _goalPresets = [
    {
      "name": "Study Routine",
      "icon": Icons.school_rounded,
      "color": AppColors.categoryStudy,
      "hint": "e.g. 4 hours AI research, Machine Learning coding, Flashcards review, 2 breaks",
    },
    {
      "name": "Gym & Hypertrophy",
      "icon": Icons.fitness_center_rounded,
      "color": AppColors.categoryGym,
      "hint": "e.g. Early morning push day, 20m cardio, high protein meals, evening walk",
    },
    {
      "name": "Deep Work Day",
      "icon": Icons.laptop_chromebook_rounded,
      "color": AppColors.categoryWork,
      "hint": "e.g. 3 Pomodoro blocks, zero-distraction coding, architecture planning, sprint sync",
    },
    {
      "name": "Healthy Balance",
      "icon": Icons.spa_rounded,
      "color": AppColors.accentEmerald,
      "hint": "e.g. 7 AM wake up, morning yoga, work block, family dinner, 8 hours sleep",
    },
  ];

  @override
  void dispose() {
    _promptDetailsController.dispose();
    super.dispose();
  }

  void _generateRoutine() {
    ref.read(aiPromptsProvider.notifier).generateRoutinePreset(
          goalType: _selectedGoalType,
          details: _promptDetailsController.text.trim().isNotEmpty
              ? _promptDetailsController.text.trim()
              : "Generate an optimal timetable with high productivity and energy levels.",
        );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final aiState = ref.watch(aiPromptsProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: Text(
          "AI Schedule Architect",
          style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero AI Prompt Header
            GlassCard(
              borderRadius: 24,
              padding: const EdgeInsets.all(20),
              borderColor: AppColors.primary.withOpacity(0.3),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.auto_awesome, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Tell AI Your Goals",
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Describe what you want to achieve today and AI will structure the ideal timetable.",
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Text(
              "SELECT GOAL FOCUS",
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
              ),
            ),
            const SizedBox(height: 10),

            // Goal Presets Grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.2,
              ),
              itemCount: _goalPresets.length,
              itemBuilder: (context, index) {
                final preset = _goalPresets[index];
                final isSelected = _selectedGoalType == preset['name'];
                final color = preset['color'] as Color;

                return GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  borderRadius: 16,
                  borderColor: isSelected ? color : null,
                  backgroundColor: isSelected ? color.withOpacity(0.18) : null,
                  onTap: () {
                    setState(() {
                      _selectedGoalType = preset['name'] as String;
                      _promptDetailsController.text = preset['hint'] as String;
                    });
                  },
                  child: Row(
                    children: [
                      Icon(preset['icon'] as IconData, color: color, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          preset['name'] as String,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            // Custom Details Field
            Text(
              "CUSTOM GOAL DETAILS & CONSTRAINTS",
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
              ),
            ),
            const SizedBox(height: 8),

            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark ? AppColors.darkGlassBorder : AppColors.lightGlassBorder,
                ),
              ),
              child: TextField(
                controller: _promptDetailsController,
                maxLines: 3,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
                decoration: const InputDecoration(
                  hintText: "Add specific times, targets, breaks, or subjects...",
                  contentPadding: EdgeInsets.all(14),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Generate Button
            GlowingButton(
              text: "Generate AI Routine",
              icon: Icons.auto_fix_high_rounded,
              isLoading: aiState.isLoading,
              onPressed: _generateRoutine,
            ),

            const SizedBox(height: 24),

            // Generated Result Preview Card
            if (aiState.generatedText.isNotEmpty) ...[
              Text(
                "GENERATED SCHEDULE PREVIEW",
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: AppColors.accentCyan,
                ),
              ),
              const SizedBox(height: 10),

              GlassCard(
                borderRadius: 20,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      aiState.generatedText,
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 13,
                        height: 1.5,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GlowingButton(
                      text: "Load Into Paste2Plan Editor",
                      icon: Icons.arrow_forward_rounded,
                      gradient: AppColors.accentGradient,
                      glowColor: AppColors.accentCyan,
                      onPressed: () {
                        ref.read(planStateProvider.notifier).setRawText(aiState.generatedText);
                        ref.read(planStateProvider.notifier).parseInputText();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: AppColors.accentEmerald,
                            content: Text("✨ Schedule loaded into editor! Tap Paste2Plan tab to review."),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ).animate().fadeIn().slideY(begin: 0.1, end: 0),
              const SizedBox(height: 36),
            ],
          ],
        ),
      ),
    );
  }
}
