import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';
import '../core/widgets/glass_card.dart';
import '../models/task_item.dart';
import '../providers/gamification_provider.dart';
import '../providers/plan_state_provider.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userStats = ref.watch(gamificationProvider);
    final planState = ref.watch(planStateProvider);
    final activePlan = planState.activePlan;

    // Calculate category distribution
    final Map<TaskCategory, int> categoryCounts = {};
    if (activePlan != null) {
      for (final t in activePlan.tasks) {
        categoryCounts[t.category] = (categoryCounts[t.category] ?? 0) + t.durationMinutes;
      }
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: Text(
          "Productivity Analytics",
          style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Metrics Grid
            Row(
              children: [
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.all(16),
                    borderRadius: 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("COMPLETED TASKS", style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.accentEmerald)),
                        const SizedBox(height: 6),
                        Text("${userStats.completedTasksCount}", style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w900, color: isDark ? Colors.white : Colors.black)),
                        Text("All-time execution", style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMutedDark)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.all(16),
                    borderRadius: 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("FOCUS MINUTES", style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.accentCyan)),
                        const SizedBox(height: 6),
                        Text("${userStats.focusMinutesTotal}m", style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w900, color: isDark ? Colors.white : Colors.black)),
                        Text("Deep work logged", style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMutedDark)),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Weekly Productivity Chart
            Text(
              "WEEKLY COMPLETION VELOCITY",
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
              ),
            ),
            const SizedBox(height: 12),

            GlassCard(
              borderRadius: 20,
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                height: 180,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: 10,
                    barTouchData: BarTouchData(enabled: true),
                    titlesData: FlTitlesData(
                      show: true,
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (val, meta) {
                            const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                            final idx = val.toInt() % 7;
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                days[idx],
                                style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondaryDark),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    barGroups: [
                      _makeBar(0, 6),
                      _makeBar(1, 8),
                      _makeBar(2, 7),
                      _makeBar(3, 9),
                      _makeBar(4, 8),
                      _makeBar(5, 5),
                      _makeBar(6, 7),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Time Breakdown by Category
            Text(
              "TIME DISTRIBUTION BY CATEGORY",
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
              ),
            ),
            const SizedBox(height: 12),

            GlassCard(
              borderRadius: 20,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _categoryRow("Study & AI Learning", "3h 30m", AppColors.categoryStudy, 0.45),
                  const Divider(color: AppColors.darkGlassBorder),
                  _categoryRow("Gym & Workouts", "1h 30m", AppColors.categoryGym, 0.20),
                  const Divider(color: AppColors.darkGlassBorder),
                  _categoryRow("Deep Work & Coding", "4h 00m", AppColors.categoryWork, 0.55),
                  const Divider(color: AppColors.darkGlassBorder),
                  _categoryRow("Meals & Nutrition", "1h 15m", AppColors.categoryMeal, 0.15),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _makeBar(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          gradient: AppColors.primaryGradient,
          width: 16,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    );
  }

  Widget _categoryRow(String label, String duration, Color color, double percent) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
              Text(duration, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 6,
              backgroundColor: AppColors.darkSurface,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}
