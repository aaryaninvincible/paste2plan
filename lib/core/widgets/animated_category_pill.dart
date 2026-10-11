import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/task_item.dart';
import '../constants/app_colors.dart';

class AnimatedCategoryPill extends StatelessWidget {
  final TaskCategory category;
  final bool isSelected;
  final VoidCallback? onTap;

  const AnimatedCategoryPill({
    super.key,
    required this.category,
    this.isSelected = false,
    this.onTap,
  });

  Color _getCategoryColor(TaskCategory cat) {
    switch (cat) {
      case TaskCategory.study:
        return AppColors.categoryStudy;
      case TaskCategory.gym:
        return AppColors.categoryGym;
      case TaskCategory.work:
        return AppColors.categoryWork;
      case TaskCategory.sleep:
        return AppColors.categorySleep;
      case TaskCategory.meal:
        return AppColors.categoryMeal;
      case TaskCategory.meeting:
        return AppColors.categoryMeeting;
      default:
        return AppColors.categoryOther;
    }
  }

  IconData _getCategoryIcon(TaskCategory cat) {
    switch (cat) {
      case TaskCategory.study:
        return Icons.menu_book_rounded;
      case TaskCategory.gym:
        return Icons.fitness_center_rounded;
      case TaskCategory.work:
        return Icons.laptop_chromebook_rounded;
      case TaskCategory.sleep:
        return Icons.bedtime_rounded;
      case TaskCategory.meal:
        return Icons.restaurant_rounded;
      case TaskCategory.meeting:
        return Icons.groups_rounded;
      case TaskCategory.health:
        return Icons.favorite_rounded;
      case TaskCategory.leisure:
        return Icons.sports_esports_rounded;
      default:
        return Icons.timer_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getCategoryColor(category);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.transparent : color.withOpacity(0.4),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _getCategoryIcon(category),
              size: 13,
              color: isSelected ? Colors.white : color,
            ),
            const SizedBox(width: 5),
            Text(
              category.name.toUpperCase(),
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
                color: isSelected ? Colors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
