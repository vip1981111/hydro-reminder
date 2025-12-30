import 'package:hive/hive.dart';
import 'water_intake.dart';

part 'daily_record.g.dart';

@HiveType(typeId: 2)
class DailyRecord extends HiveObject {
  @HiveField(0)
  final DateTime date;

  @HiveField(1)
  int totalAmount;

  @HiveField(2)
  int goal;

  @HiveField(3)
  List<WaterIntake> entries;

  DailyRecord({
    required this.date,
    this.totalAmount = 0,
    this.goal = 2000,
    List<WaterIntake>? entries,
  }) : entries = entries ?? [];

  double get progress => goal > 0 ? (totalAmount / goal).clamp(0.0, 1.0) : 0.0;

  bool get goalReached => totalAmount >= goal;

  void addEntry(WaterIntake entry) {
    entries.add(entry);
    totalAmount += entry.amount;
  }

  void removeEntry(String entryId) {
    final entry = entries.firstWhere(
      (e) => e.id == entryId,
      orElse: () => WaterIntake(
        id: '',
        amount: 0,
        dateTime: DateTime.now(),
        type: WaterType.custom,
      ),
    );
    if (entry.id.isNotEmpty) {
      entries.removeWhere((e) => e.id == entryId);
      totalAmount -= entry.amount;
    }
  }

  String get dateKey =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static String getDateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'totalAmount': totalAmount,
      'goal': goal,
      'entries': entries.map((e) => e.toJson()).toList(),
    };
  }

  factory DailyRecord.fromJson(Map<String, dynamic> json) {
    return DailyRecord(
      date: DateTime.parse(json['date'] as String),
      totalAmount: json['totalAmount'] as int,
      goal: json['goal'] as int,
      entries: (json['entries'] as List)
          .map((e) => WaterIntake.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
