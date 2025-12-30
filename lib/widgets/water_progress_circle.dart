import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../utils/app_colors.dart';

class WaterProgressCircle extends StatelessWidget {
  final double progress;
  final int currentAmount;
  final int goalAmount;
  final String unit;

  const WaterProgressCircle({
    super.key,
    required this.progress,
    required this.currentAmount,
    required this.goalAmount,
    this.unit = 'ml',
  });

  @override
  Widget build(BuildContext context) {
    final progressColor = AppColors.getProgressColor(progress);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return CircularPercentIndicator(
      radius: 120.0,
      lineWidth: 15.0,
      animation: true,
      animationDuration: 800,
      percent: progress.clamp(0.0, 1.0),
      center: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.water_drop,
            size: 40,
            color: progressColor,
          ),
          const SizedBox(height: 8),
          Text(
            '$currentAmount',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
          Text(
            '/ $goalAmount $unit',
            style: TextStyle(
              fontSize: 16,
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: progressColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${(progress * 100).toInt()}%',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: progressColor,
              ),
            ),
          ),
        ],
      ),
      circularStrokeCap: CircularStrokeCap.round,
      progressColor: progressColor,
      backgroundColor: isDark
          ? Colors.white.withValues(alpha: 0.1)
          : Colors.grey.withValues(alpha: 0.2),
    );
  }
}
