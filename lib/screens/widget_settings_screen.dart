import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';
import '../core/services/widget_service.dart';
import '../core/utils/date_time_utils.dart';
import '../core/widgets/glass_card.dart';
import '../core/widgets/glowing_button.dart';
import '../providers/plan_state_provider.dart';

class WidgetSettingsScreen extends ConsumerWidget {
  const WidgetSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final planState = ref.watch(planStateProvider);
    final activePlan = planState.activePlan;
    final nextTask = activePlan?.nextUpcomingTask;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: Text(
          "Home Screen Widgets",
          style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Preview Header
            Text(
              "LIVE WIDGET PREVIEW (ANDROID HOME SCREEN)",
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: AppColors.accentCyan,
              ),
            ),
            const SizedBox(height: 12),

            // Realistic Android Home Widget Simulation Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1B4B), // Deep indigo
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF4338CA), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "PASTE2PLAN",
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                          color: AppColors.primaryLight,
                        ),
                      ),
                      Text(
                        "${((activePlan?.completionPercentage ?? 0.0) * 100).toInt()}% Done",
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accentEmerald,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "NEXT UPCOMING EVENT",
                    style: GoogleFonts.inter(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textMutedDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    nextTask?.title ?? "No upcoming tasks",
                    style: GoogleFonts.outfit(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    nextTask != null
                        ? "🕒 ${DateTimeUtils.formatTimeOfDay(nextTask.startTime)} (Alarm active)"
                        : "Paste a routine to schedule",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentCyan,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    "🔥 7 Day Streak • ${activePlan?.remainingTasksCount ?? 0} Tasks Left",
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentAmber,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Widget Customization Options
            Text(
              "AVAILABLE WIDGET STYLES",
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
              ),
            ),
            const SizedBox(height: 12),

            GlassCard(
              borderRadius: 18,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _widgetStyleTile(
                    title: "Next Task & Alarm Widget (3x2)",
                    subtitle: "Shows real-time upcoming event, remaining count and streak",
                    icon: Icons.view_compact_rounded,
                    color: AppColors.accentCyan,
                  ),
                  const Divider(color: AppColors.darkGlassBorder),
                  _widgetStyleTile(
                    title: "Daily Progress Minimal Widget (2x2)",
                    subtitle: "Compact circular progress ring with quick completion percentage",
                    icon: Icons.pie_chart_rounded,
                    color: AppColors.primaryLight,
                  ),
                  const Divider(color: AppColors.darkGlassBorder),
                  _widgetStyleTile(
                    title: "Schedule Timeline Widget (4x3)",
                    subtitle: "Full scrollable timeline of today's schedule on your home screen",
                    icon: Icons.view_agenda_rounded,
                    color: AppColors.accentEmerald,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Force Sync Button
            GlowingButton(
              text: "Force Sync Home Screen Widgets",
              icon: Icons.refresh_rounded,
              onPressed: () async {
                await WidgetService().updateAllWidgets(activePlan);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: AppColors.accentEmerald,
                    content: Text("Home widgets refreshed with latest data!"),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _widgetStyleTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(subtitle, style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMutedDark)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
