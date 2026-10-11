import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/task_item.dart';
import '../constants/app_colors.dart';
import '../constants/sound_constants.dart';
import '../utils/date_time_utils.dart';
import 'animated_category_pill.dart';
import 'glass_card.dart';

class TimelineCard extends StatelessWidget {
  final TaskItem task;
  final ValueChanged<bool?> onToggleComplete;
  final VoidCallback? onRescheduleTap;
  final VoidCallback? onEditTap;

  const TimelineCard({
    super.key,
    required this.task,
    required this.onToggleComplete,
    this.onRescheduleTap,
    this.onEditTap,
  });

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.urgent:
        return AppColors.accentRose;
      case TaskPriority.high:
        return AppColors.accentAmber;
      case TaskPriority.medium:
        return AppColors.accentCyan;
      case TaskPriority.low:
        return AppColors.textMutedDark;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final timeRangeStr = DateTimeUtils.formatTimeRange(task.startTime, task.endTime);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        borderRadius: 18,
        borderColor: task.isCompleted
            ? AppColors.accentEmerald.withOpacity(0.3)
            : (task.priority == TaskPriority.urgent
                ? AppColors.accentRose.withOpacity(0.4)
                : null),
        backgroundColor: task.isCompleted
            ? (isDark ? Colors.black.withOpacity(0.4) : Colors.grey.shade100)
            : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Custom Checkbox
            GestureDetector(
              onTap: () => onToggleComplete(!task.isCompleted),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 24,
                height: 24,
                margin: const EdgeInsets.only(top: 2, right: 12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: task.isCompleted
                      ? AppColors.accentEmerald
                      : Colors.transparent,
                  border: Border.all(
                    color: task.isCompleted
                        ? AppColors.accentEmerald
                        : AppColors.textMutedDark,
                    width: 2,
                  ),
                ),
                child: task.isCompleted
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
              ),
            ),

            // Main Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Time & Tags Row
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.access_time_rounded, size: 12, color: AppColors.primaryLight),
                            const SizedBox(width: 4),
                            Text(
                              timeRangeStr,
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedCategoryPill(category: task.category),
                      const Spacer(),
                      if (task.isAlarmEnabled)
                        const Padding(
                          padding: EdgeInsets.only(right: 4),
                          child: Icon(Icons.alarm_on_rounded, size: 16, color: AppColors.accentCyan),
                        ),
                      if (task.isNotificationEnabled)
                        const Icon(Icons.notifications_active_rounded, size: 16, color: AppColors.accentAmber),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Task Title
                  Text(
                    task.title,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                      color: task.isCompleted
                          ? (isDark ? AppColors.textMutedDark : AppColors.textMutedLight)
                          : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Bottom detail row
                  Row(
                    children: [
                      // XP Reward
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.accentAmber.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          "+${task.xpReward} XP",
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentAmber,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Sound tone badge
                      Text(
                        "🎵 ${SoundConstants.getToneDisplayName(task.soundTone).split(' ').first}",
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
                        ),
                      ),

                      const Spacer(),

                      // Reschedule Action Button
                      if (!task.isCompleted && onRescheduleTap != null)
                        InkWell(
                          onTap: onRescheduleTap,
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            child: Row(
                              children: [
                                const Icon(Icons.update_rounded, size: 14, color: AppColors.accentCyan),
                                const SizedBox(width: 4),
                                Text(
                                  "Reschedule",
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.accentCyan,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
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
