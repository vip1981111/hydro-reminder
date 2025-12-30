import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/water_provider.dart';
import '../providers/settings_provider.dart';
import '../models/water_intake.dart';
import '../models/user_settings.dart';
import '../widgets/water_progress_circle.dart';
import '../widgets/water_button.dart';
import '../widgets/intake_history_item.dart';
import '../widgets/banner_ad_widget.dart';
import '../services/ad_service.dart';
import '../utils/app_colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _celebrationController;

  @override
  void initState() {
    super.initState();
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    super.dispose();
  }

  void _addWater(WaterType type, int amount) {
    final waterProvider = context.read<WaterProvider>();
    final previousProgress = waterProvider.getTodayProgress();

    waterProvider.addWater(amount, type);

    // Trigger interstitial ad logic
    AdService().onWaterAdded();

    final newProgress = waterProvider.getTodayProgress();

    if (previousProgress < 1.0 && newProgress >= 1.0) {
      _showGoalReachedDialog();
    }
  }

  void _showGoalReachedDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.celebration,
              size: 64,
              color: AppColors.success,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.goalReached,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.keepItUp,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  String _getTypeLabel(WaterType type) {
    final l10n = AppLocalizations.of(context)!;
    switch (type) {
      case WaterType.smallCup:
        return l10n.smallCup;
      case WaterType.mediumCup:
        return l10n.mediumCup;
      case WaterType.largeCup:
        return l10n.largeCup;
      case WaterType.bottle:
        return l10n.bottle;
      case WaterType.custom:
        return 'Custom';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer2<WaterProvider, SettingsProvider>(
      builder: (context, waterProvider, settingsProvider, child) {
        final progress = waterProvider.getTodayProgress();
        final currentAmount = waterProvider.todayIntake;
        final goalAmount = settingsProvider.dailyGoal;
        final recentEntries = waterProvider.todayEntries.reversed.take(5).toList();

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          l10n.todayProgress,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(height: 24),
                        WaterProgressCircle(
                          progress: progress,
                          currentAmount: currentAmount,
                          goalAmount: goalAmount,
                          unit: settingsProvider.unit.symbol,
                        ),
                        const SizedBox(height: 32),
                        Text(
                          l10n.addWater,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(height: 16),
                        GridView.count(
                          crossAxisCount: 4,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.75,
                          children: [
                            WaterButton(
                              type: WaterType.smallCup,
                              amount: 150,
                              label: l10n.smallCup,
                              icon: Icons.local_cafe,
                              onTap: () => _addWater(WaterType.smallCup, 150),
                            ),
                            WaterButton(
                              type: WaterType.mediumCup,
                              amount: 250,
                              label: l10n.mediumCup,
                              icon: Icons.coffee,
                              onTap: () => _addWater(WaterType.mediumCup, 250),
                            ),
                            WaterButton(
                              type: WaterType.largeCup,
                              amount: 350,
                              label: l10n.largeCup,
                              icon: Icons.local_drink,
                              onTap: () => _addWater(WaterType.largeCup, 350),
                            ),
                            WaterButton(
                              type: WaterType.bottle,
                              amount: 500,
                              label: l10n.bottle,
                              icon: Icons.liquor,
                              onTap: () => _addWater(WaterType.bottle, 500),
                            ),
                          ],
                        ),
                        if (recentEntries.isNotEmpty) ...[
                          const SizedBox(height: 32),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Recent',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimaryLight,
                                ),
                              ),
                              Text(
                                '${recentEntries.length} ${l10n.cups}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ...recentEntries.map(
                            (entry) => IntakeHistoryItem(
                              intake: entry,
                              onDelete: () => waterProvider.removeEntry(entry.id),
                              getTypeLabel: _getTypeLabel,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (!settingsProvider.isPremium) const BannerAdWidget(),
              ],
            ),
          ),
        );
      },
    );
  }
}
