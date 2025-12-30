import 'package:hive_flutter/hive_flutter.dart';
import '../models/water_intake.dart';
import '../models/daily_record.dart';
import '../models/user_settings.dart';

class StorageService {
  static const String _intakesBoxName = 'water_intakes';
  static const String _recordsBoxName = 'daily_records';
  static const String _settingsBoxName = 'settings';
  static const String _settingsKey = 'user_settings';

  late Box<WaterIntake> _intakesBox;
  late Box<DailyRecord> _recordsBox;
  late Box<UserSettings> _settingsBox;

  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;

    await Hive.initFlutter();

    // Register adapters if not already registered
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(WaterTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(WaterIntakeAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(DailyRecordAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(WaterUnitAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(UserSettingsAdapter());
    }

    _intakesBox = await Hive.openBox<WaterIntake>(_intakesBoxName);
    _recordsBox = await Hive.openBox<DailyRecord>(_recordsBoxName);
    _settingsBox = await Hive.openBox<UserSettings>(_settingsBoxName);

    _isInitialized = true;
  }

  // Water Intake Methods
  Future<void> saveWaterIntake(WaterIntake intake) async {
    await _intakesBox.put(intake.id, intake);
    await _updateDailyRecord(intake);
  }

  Future<void> _updateDailyRecord(WaterIntake intake) async {
    final dateKey = DailyRecord.getDateKey(intake.dateTime);
    DailyRecord? record = _recordsBox.get(dateKey);

    if (record == null) {
      record = DailyRecord(
        date: DateTime(
          intake.dateTime.year,
          intake.dateTime.month,
          intake.dateTime.day,
        ),
        goal: getSettings()?.dailyGoal ?? 2000,
      );
    }

    record.addEntry(intake);
    await _recordsBox.put(dateKey, record);
  }

  List<WaterIntake> getTodayIntakes() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return _intakesBox.values.where((intake) {
      final intakeDate = DateTime(
        intake.dateTime.year,
        intake.dateTime.month,
        intake.dateTime.day,
      );
      return intakeDate.isAtSameMomentAs(today);
    }).toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  List<WaterIntake> getIntakesByDate(DateTime date) {
    final targetDate = DateTime(date.year, date.month, date.day);

    return _intakesBox.values.where((intake) {
      final intakeDate = DateTime(
        intake.dateTime.year,
        intake.dateTime.month,
        intake.dateTime.day,
      );
      return intakeDate.isAtSameMomentAs(targetDate);
    }).toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  List<WaterIntake> getIntakesByDateRange(DateTime start, DateTime end) {
    final startDate = DateTime(start.year, start.month, start.day);
    final endDate = DateTime(end.year, end.month, end.day, 23, 59, 59);

    return _intakesBox.values.where((intake) {
      return intake.dateTime.isAfter(startDate.subtract(const Duration(seconds: 1))) &&
          intake.dateTime.isBefore(endDate.add(const Duration(seconds: 1)));
    }).toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  Future<void> deleteIntake(String id) async {
    final intake = _intakesBox.get(id);
    if (intake != null) {
      // Update daily record
      final dateKey = DailyRecord.getDateKey(intake.dateTime);
      final record = _recordsBox.get(dateKey);
      if (record != null) {
        record.removeEntry(id);
        await _recordsBox.put(dateKey, record);
      }
      await _intakesBox.delete(id);
    }
  }

  Future<void> clearAllData() async {
    await _intakesBox.clear();
    await _recordsBox.clear();
  }

  // Daily Record Methods
  DailyRecord? getDailyRecord(DateTime date) {
    final dateKey = DailyRecord.getDateKey(date);
    return _recordsBox.get(dateKey);
  }

  DailyRecord getOrCreateDailyRecord(DateTime date, int goal) {
    final dateKey = DailyRecord.getDateKey(date);
    DailyRecord? record = _recordsBox.get(dateKey);

    if (record == null) {
      record = DailyRecord(
        date: DateTime(date.year, date.month, date.day),
        goal: goal,
      );
      _recordsBox.put(dateKey, record);
    }

    return record;
  }

  List<DailyRecord> getWeeklyRecords() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final records = <DailyRecord>[];
    final settings = getSettings();
    final goal = settings?.dailyGoal ?? 2000;

    for (int i = 0; i < 7; i++) {
      final date = weekStart.add(Duration(days: i));
      final record = getOrCreateDailyRecord(date, goal);
      records.add(record);
    }

    return records;
  }

  List<DailyRecord> getMonthlyRecords() {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final records = <DailyRecord>[];
    final settings = getSettings();
    final goal = settings?.dailyGoal ?? 2000;

    for (int i = 0; i < daysInMonth; i++) {
      final date = monthStart.add(Duration(days: i));
      final record = getOrCreateDailyRecord(date, goal);
      records.add(record);
    }

    return records;
  }

  // Settings Methods
  Future<void> saveSettings(UserSettings settings) async {
    await _settingsBox.put(_settingsKey, settings);
  }

  UserSettings? getSettings() {
    return _settingsBox.get(_settingsKey);
  }

  UserSettings getOrCreateSettings() {
    return _settingsBox.get(_settingsKey) ?? UserSettings();
  }

  // Statistics
  int getTodayTotal() {
    return getTodayIntakes().fold(0, (sum, intake) => sum + intake.amount);
  }

  double getTodayProgress(int goal) {
    if (goal <= 0) return 0.0;
    return (getTodayTotal() / goal).clamp(0.0, 1.0);
  }
}
