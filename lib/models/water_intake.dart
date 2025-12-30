import 'package:hive/hive.dart';

part 'water_intake.g.dart';

@HiveType(typeId: 0)
enum WaterType {
  @HiveField(0)
  smallCup,
  @HiveField(1)
  mediumCup,
  @HiveField(2)
  largeCup,
  @HiveField(3)
  bottle,
  @HiveField(4)
  custom,
}

extension WaterTypeExtension on WaterType {
  int get defaultAmount {
    switch (this) {
      case WaterType.smallCup:
        return 150;
      case WaterType.mediumCup:
        return 250;
      case WaterType.largeCup:
        return 350;
      case WaterType.bottle:
        return 500;
      case WaterType.custom:
        return 0;
    }
  }

  String get icon {
    switch (this) {
      case WaterType.smallCup:
        return '🥤';
      case WaterType.mediumCup:
        return '🥛';
      case WaterType.largeCup:
        return '🍶';
      case WaterType.bottle:
        return '🍼';
      case WaterType.custom:
        return '💧';
    }
  }
}

@HiveType(typeId: 1)
class WaterIntake extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int amount;

  @HiveField(2)
  final DateTime dateTime;

  @HiveField(3)
  final WaterType type;

  WaterIntake({
    required this.id,
    required this.amount,
    required this.dateTime,
    required this.type,
  });

  factory WaterIntake.create({
    required int amount,
    required WaterType type,
  }) {
    return WaterIntake(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      amount: amount,
      dateTime: DateTime.now(),
      type: type,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'dateTime': dateTime.toIso8601String(),
      'type': type.index,
    };
  }

  factory WaterIntake.fromJson(Map<String, dynamic> json) {
    return WaterIntake(
      id: json['id'] as String,
      amount: json['amount'] as int,
      dateTime: DateTime.parse(json['dateTime'] as String),
      type: WaterType.values[json['type'] as int],
    );
  }
}
