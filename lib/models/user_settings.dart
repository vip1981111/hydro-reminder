import 'package:hive/hive.dart';

part 'user_settings.g.dart';

@HiveType(typeId: 3)
enum WaterUnit {
  @HiveField(0)
  ml,
  @HiveField(1)
  oz,
}

extension WaterUnitExtension on WaterUnit {
  String get symbol {
    switch (this) {
      case WaterUnit.ml:
        return 'ml';
      case WaterUnit.oz:
        return 'oz';
    }
  }

  double convert(int ml) {
    switch (this) {
      case WaterUnit.ml:
        return ml.toDouble();
      case WaterUnit.oz:
        return ml / 29.5735;
    }
  }

  int convertToMl(double value) {
    switch (this) {
      case WaterUnit.ml:
        return value.toInt();
      case WaterUnit.oz:
        return (value * 29.5735).toInt();
    }
  }
}

@HiveType(typeId: 4)
class UserSettings extends HiveObject {
  @HiveField(0)
  int dailyGoal;

  @HiveField(1)
  WaterUnit unit;

  @HiveField(2)
  bool reminderEnabled;

  @HiveField(3)
  int reminderInterval;

  @HiveField(4)
  int startHour;

  @HiveField(5)
  int endHour;

  @HiveField(6)
  String locale;

  @HiveField(7)
  bool isDarkMode;

  @HiveField(8)
  bool isPremium;

  UserSettings({
    this.dailyGoal = 2000,
    this.unit = WaterUnit.ml,
    this.reminderEnabled = true,
    this.reminderInterval = 60,
    this.startHour = 8,
    this.endHour = 22,
    this.locale = 'en',
    this.isDarkMode = false,
    this.isPremium = false,
  });

  UserSettings copyWith({
    int? dailyGoal,
    WaterUnit? unit,
    bool? reminderEnabled,
    int? reminderInterval,
    int? startHour,
    int? endHour,
    String? locale,
    bool? isDarkMode,
    bool? isPremium,
  }) {
    return UserSettings(
      dailyGoal: dailyGoal ?? this.dailyGoal,
      unit: unit ?? this.unit,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderInterval: reminderInterval ?? this.reminderInterval,
      startHour: startHour ?? this.startHour,
      endHour: endHour ?? this.endHour,
      locale: locale ?? this.locale,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      isPremium: isPremium ?? this.isPremium,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dailyGoal': dailyGoal,
      'unit': unit.index,
      'reminderEnabled': reminderEnabled,
      'reminderInterval': reminderInterval,
      'startHour': startHour,
      'endHour': endHour,
      'locale': locale,
      'isDarkMode': isDarkMode,
      'isPremium': isPremium,
    };
  }

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      dailyGoal: json['dailyGoal'] as int? ?? 2000,
      unit: WaterUnit.values[json['unit'] as int? ?? 0],
      reminderEnabled: json['reminderEnabled'] as bool? ?? true,
      reminderInterval: json['reminderInterval'] as int? ?? 60,
      startHour: json['startHour'] as int? ?? 8,
      endHour: json['endHour'] as int? ?? 22,
      locale: json['locale'] as String? ?? 'en',
      isDarkMode: json['isDarkMode'] as bool? ?? false,
      isPremium: json['isPremium'] as bool? ?? false,
    );
  }
}
