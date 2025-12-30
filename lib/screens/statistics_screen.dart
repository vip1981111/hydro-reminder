import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import '../providers/water_provider.dart';
import '../providers/settings_provider.dart';
import '../models/daily_record.dart';
import '../widgets/stat_card.dart';
import '../widgets/banner_ad_widget.dart';
import '../utils/app_colors.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.statistics),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor:
            isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor:
              isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
          indicatorColor: AppColors.primary,
          tabs: [
            Tab(text: l10n.weeklyStats),
            Tab(text: l10n.monthlyStats),
          ],
        ),
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          return Column(
            children: [
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _WeeklyStatsView(),
                    _MonthlyStatsView(),
                  ],
                ),
              ),
              if (!settingsProvider.isPremium) const BannerAdWidget(),
            ],
          );
        },
      ),
    );
  }
}

class _WeeklyStatsView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Consumer2<WaterProvider, SettingsProvider>(
      builder: (context, waterProvider, settingsProvider, child) {
        final weeklyData = waterProvider.getWeeklyData();
        final average = waterProvider.getWeeklyAverage();
        final bestDay = waterProvider.getBestDay(weeklyData);
        final goalReachedDays = waterProvider.getGoalReachedDays(weeklyData);
        final total = waterProvider.getTotalAmount(weeklyData);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 200,
                child: _WeeklyBarChart(
                  weeklyData: weeklyData,
                  goal: settingsProvider.dailyGoal,
                ),
              ),
              const SizedBox(height: 24),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.3,
                children: [
                  StatCard(
                    icon: Icons.analytics,
                    title: l10n.average,
                    value: '$average ml',
                    subtitle: 'per day',
                    iconColor: AppColors.primary,
                  ),
                  StatCard(
                    icon: Icons.emoji_events,
                    title: l10n.bestDay,
                    value: bestDay != null
                        ? '${bestDay.totalAmount} ml'
                        : '0 ml',
                    subtitle: bestDay != null
                        ? DateFormat('EEEE').format(bestDay.date)
                        : '-',
                    iconColor: AppColors.warning,
                  ),
                  StatCard(
                    icon: Icons.check_circle,
                    title: l10n.goalReachedDays,
                    value: '$goalReachedDays/7',
                    subtitle: 'days',
                    iconColor: AppColors.success,
                  ),
                  StatCard(
                    icon: Icons.water_drop,
                    title: l10n.total,
                    value: '${(total / 1000).toStringAsFixed(1)} L',
                    subtitle: 'this week',
                    iconColor: AppColors.accent,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MonthlyStatsView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Consumer2<WaterProvider, SettingsProvider>(
      builder: (context, waterProvider, settingsProvider, child) {
        final monthlyData = waterProvider.getMonthlyData();
        final average = waterProvider.getMonthlyAverage();
        final bestDay = waterProvider.getBestDay(monthlyData);
        final goalReachedDays = waterProvider.getGoalReachedDays(monthlyData);
        final total = waterProvider.getTotalAmount(monthlyData);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 200,
                child: _MonthlyLineChart(
                  monthlyData: monthlyData,
                  goal: settingsProvider.dailyGoal,
                ),
              ),
              const SizedBox(height: 24),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.3,
                children: [
                  StatCard(
                    icon: Icons.analytics,
                    title: l10n.average,
                    value: '$average ml',
                    subtitle: 'per day',
                    iconColor: AppColors.primary,
                  ),
                  StatCard(
                    icon: Icons.emoji_events,
                    title: l10n.bestDay,
                    value: bestDay != null
                        ? '${bestDay.totalAmount} ml'
                        : '0 ml',
                    subtitle: bestDay != null
                        ? DateFormat('MMM d').format(bestDay.date)
                        : '-',
                    iconColor: AppColors.warning,
                  ),
                  StatCard(
                    icon: Icons.check_circle,
                    title: l10n.goalReachedDays,
                    value: '$goalReachedDays/${monthlyData.length}',
                    subtitle: 'days',
                    iconColor: AppColors.success,
                  ),
                  StatCard(
                    icon: Icons.water_drop,
                    title: l10n.total,
                    value: '${(total / 1000).toStringAsFixed(1)} L',
                    subtitle: 'this month',
                    iconColor: AppColors.accent,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WeeklyBarChart extends StatelessWidget {
  final List<DailyRecord> weeklyData;
  final int goal;

  const _WeeklyBarChart({
    required this.weeklyData,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: (goal * 1.2).toDouble(),
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            tooltipBgColor: isDark ? AppColors.surfaceDark : Colors.white,
            tooltipPadding: const EdgeInsets.all(8),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${weeklyData[groupIndex].totalAmount} ml',
                TextStyle(
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 && value.toInt() < days.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      days[value.toInt()],
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  );
                }
                return const Text('');
              },
              reservedSize: 30,
            ),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: goal / 2,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.grey.withValues(alpha: 0.2),
              strokeWidth: 1,
              dashArray: [5, 5],
            );
          },
        ),
        barGroups: List.generate(
          weeklyData.length,
          (index) => BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: weeklyData[index].totalAmount.toDouble(),
                color: weeklyData[index].goalReached
                    ? AppColors.success
                    : AppColors.primary,
                width: 20,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthlyLineChart extends StatelessWidget {
  final List<DailyRecord> monthlyData;
  final int goal;

  const _MonthlyLineChart({
    required this.monthlyData,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: goal / 2,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.grey.withValues(alpha: 0.2),
              strokeWidth: 1,
              dashArray: [5, 5],
            );
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 7,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 && value.toInt() < monthlyData.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      '${value.toInt() + 1}',
                      style: TextStyle(
                        fontSize: 10,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  );
                }
                return const Text('');
              },
              reservedSize: 30,
            ),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: (monthlyData.length - 1).toDouble(),
        minY: 0,
        maxY: (goal * 1.5).toDouble(),
        lineBarsData: [
          LineChartBarData(
            spots: List.generate(
              monthlyData.length,
              (index) => FlSpot(
                index.toDouble(),
                monthlyData[index].totalAmount.toDouble(),
              ),
            ),
            isCurved: true,
            color: AppColors.primary,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.primary.withValues(alpha: 0.2),
            ),
          ),
          LineChartBarData(
            spots: List.generate(
              monthlyData.length,
              (index) => FlSpot(index.toDouble(), goal.toDouble()),
            ),
            isCurved: false,
            color: AppColors.success.withValues(alpha: 0.5),
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            dashArray: [5, 5],
          ),
        ],
        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            tooltipBgColor: isDark ? AppColors.surfaceDark : Colors.white,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                if (spot.barIndex == 1) return null;
                return LineTooltipItem(
                  '${spot.y.toInt()} ml',
                  TextStyle(
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }
}
