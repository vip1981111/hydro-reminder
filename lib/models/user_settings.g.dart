// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_settings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserSettingsAdapter extends TypeAdapter<UserSettings> {
  @override
  final int typeId = 4;

  @override
  UserSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserSettings(
      dailyGoal: fields[0] as int,
      unit: fields[1] as WaterUnit,
      reminderEnabled: fields[2] as bool,
      reminderInterval: fields[3] as int,
      startHour: fields[4] as int,
      endHour: fields[5] as int,
      locale: fields[6] as String,
      isDarkMode: fields[7] as bool,
      isPremium: fields[8] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, UserSettings obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.dailyGoal)
      ..writeByte(1)
      ..write(obj.unit)
      ..writeByte(2)
      ..write(obj.reminderEnabled)
      ..writeByte(3)
      ..write(obj.reminderInterval)
      ..writeByte(4)
      ..write(obj.startHour)
      ..writeByte(5)
      ..write(obj.endHour)
      ..writeByte(6)
      ..write(obj.locale)
      ..writeByte(7)
      ..write(obj.isDarkMode)
      ..writeByte(8)
      ..write(obj.isPremium);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class WaterUnitAdapter extends TypeAdapter<WaterUnit> {
  @override
  final int typeId = 3;

  @override
  WaterUnit read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return WaterUnit.ml;
      case 1:
        return WaterUnit.oz;
      default:
        return WaterUnit.ml;
    }
  }

  @override
  void write(BinaryWriter writer, WaterUnit obj) {
    switch (obj) {
      case WaterUnit.ml:
        writer.writeByte(0);
        break;
      case WaterUnit.oz:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WaterUnitAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
