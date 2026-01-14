import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/water_intake.dart';
import '../models/daily_record.dart';

class WaterProvider extends ChangeNotifier {
  late Box<DailyRecord> _recordsBox;
  DailyRecord? _todayRecord;
  int _dailyGoal = 2000;

  int get todayIntake => _todayRecord?.totalAmount ?? 0;
  List<WaterIntake> get todayEntries => _todayRecord?.entries ?? [];
  int get dailyGoal => _dailyGoal;
  DailyRecord? get todayRecord => _todayRecord;

  Future<void> init() async {
    _recordsBox = await Hive.openBox<DailyRecord>('daily_records');
    _loadTodayRecord();
  }

  void setDailyGoal(int goal) {
    _dailyGoal = goal;
    if (_todayRecord != null) {
      _todayRecord!.goal = goal;
      _todayRecord!.save();
    }
    notifyListeners();
  }

  void _loadTodayRecord() {
    final today = DateTime.now();
    final dateKey = DailyRecord.getDateKey(today);

    _todayRecord = _recordsBox.get(dateKey);

    if (_todayRecord == null) {
      _todayRecord = DailyRecord(
        date: DateTime(today.year, today.month, today.day),
        goal: _dailyGoal,
      );
      _recordsBox.put(dateKey, _todayRecord!);
    }

    notifyListeners();
  }

  Future<void> addWater(int amount, WaterType type) async {
    if (_todayRecord == null) {
      _loadTodayRecord();
    }

    final entry = WaterIntake.create(amount: amount, type: type);
    _todayRecord!.addEntry(entry);
    await _todayRecord!.save();

    notifyListeners();
  }

  Future<void> removeEntry(String id) async {
    if (_todayRecord == null) return;

    _todayRecord!.removeEntry(id);
    await _todayRecord!.save();

    notifyListeners();
  }

  double getTodayProgress() {
    if (_todayRecord == null || _dailyGoal == 0) return 0.0;
    return (_todayRecord!.totalAmount / _dailyGoal).clamp(0.0, 1.0);
  }

  List<DailyRecord> getWeeklyData() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));

    List<DailyRecord> weeklyData = [];

    for (int i = 0; i < 7; i++) {
      final date = weekStart.add(Duration(days: i));
      final dateKey = DailyRecord.getDateKey(date);
      final record = _recordsBox.get(dateKey);

      if (record != null) {
        weeklyData.add(record);
      } else {
        weeklyData.add(DailyRecord(
          date: date,
          goal: _dailyGoal,
        ));
      }
    }

    return weeklyData;
  }

  List<DailyRecord> getMonthlyData() {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;

    List<DailyRecord> monthlyData = [];

    for (int i = 0; i < daysInMonth; i++) {
      final date = monthStart.add(Duration(days: i));
      final dateKey = DailyRecord.getDateKey(date);
      final record = _recordsBox.get(dateKey);

      if (record != null) {
        monthlyData.add(record);
      } else {
        monthlyData.add(DailyRecord(
          date: date,
          goal: _dailyGoal,
        ));
      }
    }

    return monthlyData;
  }

  int getWeeklyAverage() {
    final weeklyData = getWeeklyData();
    if (weeklyData.isEmpty) return 0;

    int total = 0;
    int count = 0;

    for (final record in weeklyData) {
      if (record.totalAmount > 0) {
        total += record.totalAmount;
        count++;
      }
    }

    return count > 0 ? (total / count).round() : 0;
  }

  int getMonthlyAverage() {
    final monthlyData = getMonthlyData();
    if (monthlyData.isEmpty) return 0;

    int total = 0;
    int count = 0;

    for (final record in monthlyData) {
      if (record.totalAmount > 0) {
        total += record.totalAmount;
        count++;
      }
    }

    return count > 0 ? (total / count).round() : 0;
  }

  DailyRecord? getBestDay(List<DailyRecord> records) {
    if (records.isEmpty) return null;

    DailyRecord? best;
    for (final record in records) {
      if (best == null || record.totalAmount > best.totalAmount) {
        best = record;
      }
    }
    return best;
  }

  int getGoalReachedDays(List<DailyRecord> records) {
    return records.where((r) => r.goalReached).length;
  }

  int getTotalAmount(List<DailyRecord> records) {
    return records.fold(0, (sum, r) => sum + r.totalAmount);
  }

  void checkAndResetForNewDay() {
    final now = DateTime.now();
    if (_todayRecord != null) {
      final recordDate = _todayRecord!.date;
      if (recordDate.day != now.day ||
          recordDate.month != now.month ||
          recordDate.year != now.year) {
        _loadTodayRecord();
      }
    }
  }

  /// Add demo data for screenshots - REMOVE AFTER SCREENSHOTS
  Future<void> addDemoData() async {
    final now = DateTime.now();

    // Today: 1250ml (62.5%)
    final todayKey = DailyRecord.getDateKey(now);
    var todayRec = DailyRecord(
      date: DateTime(now.year, now.month, now.day),
      goal: _dailyGoal,
      totalAmount: 1250,
      entries: [
        WaterIntake.create(amount: 250, type: WaterType.mediumCup),
        WaterIntake.create(amount: 250, type: WaterType.mediumCup),
        WaterIntake.create(amount: 250, type: WaterType.mediumCup),
        WaterIntake.create(amount: 500, type: WaterType.bottle),
      ],
    );
    await _recordsBox.put(todayKey, todayRec);

    // Past days data
    final daysData = [
      (1, 2000),  // Yesterday: 100%
      (2, 1500),  // 2 days ago
      (3, 1750),  // 3 days ago
      (4, 2000),  // 4 days ago: 100%
      (5, 1800),  // 5 days ago
      (6, 1600),  // 6 days ago
    ];

    for (final (daysAgo, amount) in daysData) {
      final date = now.subtract(Duration(days: daysAgo));
      final key = DailyRecord.getDateKey(date);
      final record = DailyRecord(
        date: DateTime(date.year, date.month, date.day),
        goal: _dailyGoal,
        totalAmount: amount,
      );
      await _recordsBox.put(key, record);
    }

    _loadTodayRecord();
  }
}
