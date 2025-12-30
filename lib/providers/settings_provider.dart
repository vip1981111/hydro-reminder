import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_settings.dart';
import '../services/notification_service.dart';

class SettingsProvider extends ChangeNotifier {
  late Box<UserSettings> _settingsBox;
  UserSettings _settings = UserSettings();
  final NotificationService _notificationService = NotificationService();

  UserSettings get settings => _settings;

  int get dailyGoal => _settings.dailyGoal;
  WaterUnit get unit => _settings.unit;
  bool get reminderEnabled => _settings.reminderEnabled;
  int get reminderInterval => _settings.reminderInterval;
  int get startHour => _settings.startHour;
  int get endHour => _settings.endHour;
  String get locale => _settings.locale;
  bool get isDarkMode => _settings.isDarkMode;
  bool get isPremium => _settings.isPremium;

  ThemeMode get themeMode =>
      _settings.isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Locale get appLocale => Locale(_settings.locale);

  Future<void> init() async {
    _settingsBox = await Hive.openBox<UserSettings>('settings');
    await _notificationService.init();
    _loadSettings();

    // Schedule reminders if enabled
    if (_settings.reminderEnabled) {
      await _scheduleReminders();
    }
  }

  void _loadSettings() {
    _settings = _settingsBox.get('user_settings') ?? UserSettings();
    notifyListeners();
  }

  Future<void> _saveSettings() async {
    await _settingsBox.put('user_settings', _settings);
    notifyListeners();
  }

  Future<void> _scheduleReminders() async {
    if (_settings.reminderEnabled) {
      await _notificationService.scheduleDailyReminders(
        intervalMinutes: _settings.reminderInterval,
        startHour: _settings.startHour,
        endHour: _settings.endHour,
        title: 'Time to Hydrate! 💧',
        body: 'Don\'t forget to drink water and stay healthy!',
      );
    } else {
      await _notificationService.cancelAllReminders();
    }
  }

  Future<bool> requestNotificationPermissions() async {
    return await _notificationService.requestPermissions();
  }

  Future<void> updateDailyGoal(int goal) async {
    _settings = _settings.copyWith(dailyGoal: goal);
    await _saveSettings();
  }

  Future<void> updateUnit(WaterUnit unit) async {
    _settings = _settings.copyWith(unit: unit);
    await _saveSettings();
  }

  Future<void> toggleReminders(bool enabled) async {
    _settings = _settings.copyWith(reminderEnabled: enabled);
    await _saveSettings();
    await _scheduleReminders();
  }

  Future<void> updateReminderInterval(int minutes) async {
    _settings = _settings.copyWith(reminderInterval: minutes);
    await _saveSettings();
    if (_settings.reminderEnabled) {
      await _scheduleReminders();
    }
  }

  Future<void> updateStartHour(int hour) async {
    _settings = _settings.copyWith(startHour: hour);
    await _saveSettings();
    if (_settings.reminderEnabled) {
      await _scheduleReminders();
    }
  }

  Future<void> updateEndHour(int hour) async {
    _settings = _settings.copyWith(endHour: hour);
    await _saveSettings();
    if (_settings.reminderEnabled) {
      await _scheduleReminders();
    }
  }

  Future<void> updateLocale(String locale) async {
    _settings = _settings.copyWith(locale: locale);
    await _saveSettings();
  }

  Future<void> toggleDarkMode() async {
    _settings = _settings.copyWith(isDarkMode: !_settings.isDarkMode);
    await _saveSettings();
  }

  Future<void> setDarkMode(bool value) async {
    _settings = _settings.copyWith(isDarkMode: value);
    await _saveSettings();
  }

  Future<void> setPremium(bool value) async {
    _settings = _settings.copyWith(isPremium: value);
    await _saveSettings();
  }

  String formatAmount(int ml) {
    if (_settings.unit == WaterUnit.oz) {
      final oz = _settings.unit.convert(ml);
      return '${oz.toStringAsFixed(1)} oz';
    }
    return '$ml ml';
  }
}
