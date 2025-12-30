import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../l10n/app_localizations.dart';
import '../providers/settings_provider.dart';
import '../providers/water_provider.dart';
import '../models/user_settings.dart';
import '../services/purchase_service.dart';
import '../services/ad_service.dart';
import '../screens/premium_screen.dart';
import '../utils/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor:
            isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionTitle(l10n.dailyGoal, isDark),
              _buildGoalSlider(context, settingsProvider, l10n),
              const SizedBox(height: 24),
              _buildSectionTitle(l10n.reminders, isDark),
              _buildReminderSettings(context, settingsProvider, l10n, isDark),
              const SizedBox(height: 24),
              _buildSectionTitle(l10n.settings, isDark),
              _buildGeneralSettings(context, settingsProvider, l10n, isDark),
              const SizedBox(height: 24),
              _buildSectionTitle(l10n.about, isDark),
              _buildAboutSection(context, settingsProvider, l10n, isDark),
              const SizedBox(height: 32),
              _buildVersionInfo(isDark),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
        ),
      ),
    );
  }

  Widget _buildGoalSlider(
    BuildContext context,
    SettingsProvider settingsProvider,
    AppLocalizations l10n,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.water_drop,
                color: AppColors.primary,
                size: 32,
              ),
              const SizedBox(width: 8),
              Text(
                '${settingsProvider.dailyGoal} ${l10n.ml}',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Slider(
            value: settingsProvider.dailyGoal.toDouble(),
            min: 1000,
            max: 4000,
            divisions: 30,
            label: '${settingsProvider.dailyGoal} ml',
            onChanged: (value) {
              settingsProvider.updateDailyGoal(value.toInt());
              context.read<WaterProvider>().setDailyGoal(value.toInt());
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '1000 ml',
                style: TextStyle(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
              Text(
                '4000 ml',
                style: TextStyle(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReminderSettings(
    BuildContext context,
    SettingsProvider settingsProvider,
    AppLocalizations l10n,
    bool isDark,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          SwitchListTile(
            title: Text(l10n.enableReminders),
            value: settingsProvider.reminderEnabled,
            onChanged: (value) => settingsProvider.toggleReminders(value),
            secondary: const Icon(Icons.notifications_active),
          ),
          if (settingsProvider.reminderEnabled) ...[
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.timer),
              title: Text(l10n.reminderInterval),
              trailing: DropdownButton<int>(
                value: settingsProvider.reminderInterval,
                underline: const SizedBox(),
                items: [
                  DropdownMenuItem(value: 30, child: Text('30 ${l10n.minutes}')),
                  DropdownMenuItem(value: 60, child: Text('1 ${l10n.hour}')),
                  DropdownMenuItem(value: 120, child: Text('2 ${l10n.hours}')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    settingsProvider.updateReminderInterval(value);
                  }
                },
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.access_time),
              title: Text(l10n.startTime),
              trailing: Text(
                '${settingsProvider.startHour}:00',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onTap: () => _selectTime(context, settingsProvider, true),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.access_time_filled),
              title: Text(l10n.endTime),
              trailing: Text(
                '${settingsProvider.endHour}:00',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onTap: () => _selectTime(context, settingsProvider, false),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _selectTime(
    BuildContext context,
    SettingsProvider settingsProvider,
    bool isStartTime,
  ) async {
    final initialHour = isStartTime
        ? settingsProvider.startHour
        : settingsProvider.endHour;

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initialHour, minute: 0),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (picked != null) {
      if (isStartTime) {
        settingsProvider.updateStartHour(picked.hour);
      } else {
        settingsProvider.updateEndHour(picked.hour);
      }
    }
  }

  Widget _buildGeneralSettings(
    BuildContext context,
    SettingsProvider settingsProvider,
    AppLocalizations l10n,
    bool isDark,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l10n.language),
            trailing: DropdownButton<String>(
              value: settingsProvider.locale,
              underline: const SizedBox(),
              items: const [
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'ar', child: Text('العربية')),
              ],
              onChanged: (value) {
                if (value != null) {
                  settingsProvider.updateLocale(value);
                }
              },
            ),
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: Text(l10n.darkMode),
            value: settingsProvider.isDarkMode,
            onChanged: (value) => settingsProvider.setDarkMode(value),
            secondary: Icon(
              settingsProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.straighten),
            title: const Text('Unit'),
            trailing: DropdownButton<WaterUnit>(
              value: settingsProvider.unit,
              underline: const SizedBox(),
              items: const [
                DropdownMenuItem(value: WaterUnit.ml, child: Text('ml')),
                DropdownMenuItem(value: WaterUnit.oz, child: Text('oz')),
              ],
              onChanged: (value) {
                if (value != null) {
                  settingsProvider.updateUnit(value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSection(
    BuildContext context,
    SettingsProvider settingsProvider,
    AppLocalizations l10n,
    bool isDark,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          if (!settingsProvider.isPremium) ...[
            ListTile(
              leading: const Icon(Icons.workspace_premium, color: Colors.amber),
              title: Text(l10n.removeAds),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PremiumScreen()),
                );
              },
            ),
            const Divider(height: 1),
          ],
          ListTile(
            leading: const Icon(Icons.restore),
            title: Text(l10n.restorePurchases),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _handleRestorePurchases(settingsProvider),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.star, color: Colors.orange),
            title: Text(l10n.rateApp),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Thank you for your support!')),
              );
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.share, color: AppColors.primary),
            title: Text(l10n.shareApp),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Share.share(
                'Stay hydrated with Hydro Reminder! Download now: https://example.com/hydro-reminder',
              );
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.email, color: AppColors.accent),
            title: Text(l10n.contactUs),
            subtitle: const Text('vip1981.1@gmail.com'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final Uri emailUri = Uri(
                scheme: 'mailto',
                path: 'vip1981.1@gmail.com',
                query: 'subject=Hydro Reminder Feedback',
              );
              if (await canLaunchUrl(emailUri)) {
                await launchUrl(emailUri);
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _handleRestorePurchases(SettingsProvider settingsProvider) async {
    final purchaseService = PurchaseService();
    await purchaseService.restorePurchases();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Checking for previous purchases...')),
    );

    purchaseService.premiumStatusStream.listen((isPremium) {
      if (isPremium) {
        settingsProvider.setPremium(true);
        AdService().setPremiumStatus(true);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Purchases restored successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    });
  }

  Widget _buildVersionInfo(bool isDark) {
    return Center(
      child: Text(
        'Version 1.0.0',
        style: TextStyle(
          color: isDark
              ? AppColors.textSecondaryDark
              : AppColors.textSecondaryLight,
          fontSize: 14,
        ),
      ),
    );
  }
}
