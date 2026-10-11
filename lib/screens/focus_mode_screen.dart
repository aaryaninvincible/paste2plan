import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';
import '../core/widgets/glass_card.dart';
import '../core/widgets/glowing_button.dart';
import '../core/widgets/modern_progress_ring.dart';
import '../providers/focus_timer_provider.dart';

class FocusModeScreen extends ConsumerWidget {
  final String taskTitle;

  const FocusModeScreen({super.key, this.taskTitle = "Deep Work Session"});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final focusState = ref.watch(focusTimerProvider);
    final focusNotifier = ref.read(focusTimerProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: Text(
          "Focus Mode (DND)",
          style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Active Task Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.do_not_disturb_on_rounded, color: AppColors.accentRose, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      focusState.activeTaskTitle.isNotEmpty ? focusState.activeTaskTitle : taskTitle,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 36),

              // Big Animated Pomodoro Ring
              ModernProgressRing(
                percentage: focusState.progress,
                radius: 120,
                lineWidth: 16,
                gradient: AppColors.primaryGradient,
                centerSubtitle: focusState.isRunning ? "STAY FOCUSED" : "READY",
              ),

              const SizedBox(height: 24),

              // Big Digits
              Text(
                focusState.formattedTime,
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 32),

              // Control Actions
              if (!focusState.isRunning) ...[
                GlowingButton(
                  text: "Start 25m Focus Block",
                  icon: Icons.play_arrow_rounded,
                  onPressed: () {
                    focusNotifier.startFocusSession(taskTitle: taskTitle, minutes: 25);
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () {
                    focusNotifier.startFocusSession(taskTitle: taskTitle, minutes: 50);
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.darkGlassBorder),
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    "Start 50m Deep Block (+100 XP)",
                    style: GoogleFonts.inter(color: AppColors.textSecondaryDark, fontWeight: FontWeight.w600),
                  ),
                ),
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      child: GlowingButton(
                        text: focusState.isPaused ? "Resume" : "Pause",
                        icon: focusState.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                        onPressed: () => focusNotifier.togglePause(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => focusNotifier.stopSession(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.darkCard,
                          foregroundColor: AppColors.accentRose,
                          minimumSize: const Size(double.infinity, 54),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                        child: Text("End Session", style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 36),

              // DND Status Pill
              GlassCard(
                borderRadius: 16,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shield_rounded, color: AppColors.accentCyan, size: 20),
                        const SizedBox(width: 10),
                        Text(
                          "Do Not Disturb Automation",
                          style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
                        ),
                      ],
                    ),
                    Switch(
                      value: focusState.isDndActive,
                      activeColor: AppColors.accentCyan,
                      onChanged: (val) => focusNotifier.toggleDnd(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
