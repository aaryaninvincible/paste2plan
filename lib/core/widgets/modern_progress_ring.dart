import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../constants/app_colors.dart';

class ModernProgressRing extends StatelessWidget {
  final double percentage; // 0.0 to 1.0
  final double radius;
  final double lineWidth;
  final String? centerSubtitle;
  final LinearGradient gradient;

  const ModernProgressRing({
    super.key,
    required this.percentage,
    this.radius = 70.0,
    this.lineWidth = 12.0,
    this.centerSubtitle,
    this.gradient = AppColors.primaryGradient,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pctInt = (percentage.clamp(0.0, 1.0) * 100).toInt();

    return CircularPercentIndicator(
      radius: radius,
      lineWidth: lineWidth,
      animation: true,
      animationDuration: 1000,
      percent: percentage.clamp(0.0, 1.0),
      circularStrokeCap: CircularStrokeCap.round,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightCard,
      linearGradient: gradient,
      center: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "$pctInt%",
            style: GoogleFonts.outfit(
              fontSize: radius * 0.42,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            ),
          ),
          if (centerSubtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              centerSubtitle!,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
