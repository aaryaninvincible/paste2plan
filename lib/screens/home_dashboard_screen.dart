import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';
import '../core/services/pdf_export_service.dart';
import '../core/utils/date_time_utils.dart';
import '../core/utils/reschedule_engine.dart';
import '../core/widgets/glass_card.dart';
import '../core/widgets/glowing_button.dart';
import '../core/widgets/modern_progress_ring.dart';
import '../core/widgets/streak_badge.dart';
import '../core/widgets/timeline_card.dart';
import '../providers/gamification_provider.dart';
import '../providers/plan_state_provider.dart';
import 'calendar_view_screen.dart';
import 'focus_mode_screen.dart';
import 'widget_settings_screen.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  void _showRescheduleDialog(BuildContext context, WidgetRef ref, String taskId, String taskTitle) {
    final state = ref.read(planStateProvider);
    final tasks = state.activePlan?.tasks ?? [];
    final suggestedSlot = RescheduleEngine.findNextAvailableSlot(tasks);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        TimeOfDay selectedTime = suggestedSlot;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.auto_fix_high_rounded, color: AppColors.accentCyan),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Smart Reschedule",
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              taskTitle,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: AppColors.textSecondaryDark,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.darkCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.darkGlassBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Suggested Conflict-Free Slot",
                              style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMutedDark),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              DateTimeUtils.formatTimeOfDay(selectedTime),
                              style: GoogleFonts.outfit(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.accentCyan,
                              ),
                            ),
                          ],
                        ),
                        ElevatedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: selectedTime,
                            );
                            if (picked != null) {
                              setModalState(() => selectedTime = picked);
                            }
                          },
                          icon: const Icon(Icons.edit_calendar_rounded, size: 16),
                          label: const Text("Pick Time"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  GlowingButton(
                    text: "Confirm & Adjust Remaining Tasks",
                    icon: Icons.check_circle_rounded,
                    onPressed: () {
                      ref.read(planStateProvider.notifier).rescheduleTask(taskId, selectedTime);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AppColors.darkSurface,
                          content: Text("Rescheduled to ${DateTimeUtils.formatTimeOfDay(selectedTime)}!"),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final planState = ref.watch(planStateProvider);
    final userStats = ref.watch(gamificationProvider);
    final activePlan = planState.activePlan;
    final nextTask = activePlan?.nextUpcomingTask;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Today's Plan",
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            Text(
              DateTimeUtils.formatDateHuman(DateTime.now()),
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
        actions: [
          StreakBadge(streakDays: userStats.currentStreakDays),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded, color: AppColors.accentCyan),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CalendarViewScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.widgets_outlined, color: AppColors.primaryLight),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WidgetSettingsScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Level & XP Progress Bar
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              borderRadius: 16,
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        "Lv${userStats.level}",
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              userStats.rankTitle,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                              ),
                            ),
                            Text(
                              "${userStats.currentLevelXp}/250 XP",
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.accentCyan,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: userStats.levelProgress,
                            minHeight: 6,
                            backgroundColor: isDark ? AppColors.darkSurface : Colors.grey.shade300,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accentCyan),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: 0.1, end: 0),

            const SizedBox(height: 18),

            // Daily Progress Hero Card
            GlassCard(
              borderRadius: 24,
              padding: const EdgeInsets.all(20),
              borderColor: AppColors.primary.withOpacity(0.3),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.accentEmerald.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "DAILY EXECUTION",
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                              color: AppColors.accentEmerald,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          activePlan?.title ?? "No Active Routine",
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          activePlan != null
                              ? "${activePlan.completedTasksCount} of ${activePlan.tasks.length} tasks completed"
                              : "Paste a routine to auto-create alarms",
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            if (activePlan != null)
                              ElevatedButton.icon(
                                onPressed: () => PdfExportService().exportAndPrintPlan(activePlan),
                                icon: const Icon(Icons.picture_as_pdf_rounded, size: 14),
                                label: const Text("Export PDF"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.darkSurface,
                                  foregroundColor: AppColors.primaryLight,
                                  textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  ModernProgressRing(
                    percentage: activePlan?.completionPercentage ?? 0.0,
                    radius: 54,
                    lineWidth: 10,
                    centerSubtitle: "Productivity",
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0),

            const SizedBox(height: 20),

            // Next Task Hero Banner
            if (nextTask != null) ...[
              Text(
                "NEXT UPCOMING TASK",
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: AppColors.accentCyan,
                ),
              ),
              const SizedBox(height: 8),
              GlassCard(
                borderRadius: 20,
                borderColor: AppColors.accentCyan.withOpacity(0.4),
                backgroundColor: AppColors.primary.withOpacity(0.08),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.alarm_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nextTask.title,
                            style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "🕒 ${DateTimeUtils.formatTimeOfDay(nextTask.startTime)} (${nextTask.durationMinutes}m duration)",
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accentCyan,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.timer_outlined, color: AppColors.accentAmber),
                      tooltip: "Start Focus Pomodoro",
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FocusModeScreen(taskTitle: nextTask.title),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 20),
            ],

            // Action Quick Tools Row
            Row(
              children: [
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    borderRadius: 16,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FocusModeScreen(taskTitle: "Deep Work Session"),
                        ),
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.hourglass_top_rounded, color: AppColors.accentViolet, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          "Focus Timer",
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    borderRadius: 16,
                    onTap: () {
                      if (activePlan != null) {
                        PdfExportService().sharePlanAsText(activePlan);
                      }
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.share_rounded, color: AppColors.accentCyan, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          "Share Routine",
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Timeline Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "TODAY'S TIMELINE",
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
                  ),
                ),
                if (activePlan != null)
                  Text(
                    "${activePlan.tasks.length} Events Scheduled",
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryLight,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 12),

            // Timeline Task Cards
            if (activePlan == null || activePlan.tasks.isEmpty)
              GlassCard(
                borderRadius: 20,
                padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(Icons.playlist_add_check_rounded, size: 48, color: AppColors.primaryLight),
                      const SizedBox(height: 12),
                      Text(
                        "No Active Schedule For Today",
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Paste a routine in Paste2Plan tab to automatically generate alarms and timeline.",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.textSecondaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: activePlan.tasks.length,
                itemBuilder: (context, index) {
                  final task = activePlan.tasks[index];
                  return TimelineCard(
                    task: task,
                    onToggleComplete: (val) {
                      ref.read(planStateProvider.notifier).toggleTaskCompletion(task.id, val ?? false);
                    },
                    onRescheduleTap: () {
                      _showRescheduleDialog(context, ref, task.id, task.title);
                    },
                  );
                },
              ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
