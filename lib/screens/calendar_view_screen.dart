import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../core/constants/app_colors.dart';
import '../core/services/calendar_sync_service.dart';
import '../core/widgets/glass_card.dart';
import '../core/widgets/timeline_card.dart';
import '../providers/plan_state_provider.dart';

class CalendarViewScreen extends ConsumerStatefulWidget {
  const CalendarViewScreen({super.key});

  @override
  ConsumerState<CalendarViewScreen> createState() => _CalendarViewScreenState();
}

class _CalendarViewScreenState extends ConsumerState<CalendarViewScreen> {
  DateTime _selectedDate = DateTime.now();
  bool _isSyncing = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final planState = ref.watch(planStateProvider);
    final activePlan = planState.activePlan;

    // Generate current week days
    final now = DateTime.now();
    final firstDayOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final weekDays = List.generate(7, (i) => firstDayOfWeek.add(Duration(days: i)));

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: Text(
          "Calendar Sync",
          style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Calendar Sync Action Banner
            GlassCard(
              borderRadius: 20,
              padding: const EdgeInsets.all(16),
              borderColor: AppColors.accentCyan.withOpacity(0.3),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.accentCyan.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.sync_rounded, color: AppColors.accentCyan, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Device Calendar Integration",
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Sync all scheduled alarms as Google Calendar events",
                          style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondaryDark),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _isSyncing || activePlan == null
                        ? null
                        : () async {
                            setState(() => _isSyncing = true);
                            final success = await CalendarSyncService().syncTasksToCalendar(activePlan.tasks);
                            setState(() => _isSyncing = false);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: success ? AppColors.accentEmerald : AppColors.accentRose,
                                  content: Text(success ? "Synced to Calendar!" : "Calendar sync failed/permission denied"),
                                ),
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentCyan,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: _isSyncing
                        ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text("Sync Now"),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Horizontal Week Strip
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: weekDays.map((date) {
                final isSelected = date.day == _selectedDate.day && date.month == _selectedDate.month;
                final isToday = date.day == now.day && date.month == now.month;

                return GestureDetector(
                  onTap: () => setState(() => _selectedDate = date),
                  child: Container(
                    width: 44,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : (isDark ? AppColors.darkCard : AppColors.lightCard),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isToday
                            ? AppColors.accentCyan
                            : (isSelected ? Colors.transparent : (isDark ? AppColors.darkGlassBorder : AppColors.lightGlassBorder)),
                        width: isToday ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          DateFormat('E').format(date).substring(0, 1),
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : AppColors.textMutedDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "${date.day}",
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: isSelected ? Colors.white : (isDark ? Colors.white : Colors.black),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // Selected Date Schedule
            Text(
              "SCHEDULE FOR ${DateFormat('MMMM d, yyyy').format(_selectedDate).toUpperCase()}",
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
              ),
            ),
            const SizedBox(height: 12),

            if (activePlan == null || activePlan.tasks.isEmpty)
              GlassCard(
                borderRadius: 20,
                padding: const EdgeInsets.all(28),
                child: Center(
                  child: Text(
                    "No events scheduled for this day.",
                    style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondaryDark),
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
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
