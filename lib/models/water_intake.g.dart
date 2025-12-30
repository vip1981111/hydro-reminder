// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'water_intake.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WaterIntakeAdapter extends TypeAdapter<WaterIntake> {
  @override
  final int typeId = 1;

  @override
  WaterIntake read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WaterIntake(
      id: fields[0] as String,
      amount: fields[1] as int,
      dateTime: fields[2] as DateTime,
      type: fields[3] as WaterType,
    );
  }

  @override
  void write(BinaryWriter writer, WaterIntake obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.dateTime)
      ..writeByte(3)
      ..write(obj.type);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WaterIntakeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class WaterTypeAdapter extends TypeAdapter<WaterType> {
  @override
  final int typeId = 0;

  @override
  WaterType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return WaterType.smallCup;
      case 1:
        return WaterType.mediumCup;
      case 2:
        return WaterType.largeCup;
      case 3:
        return WaterType.bottle;
      case 4:
        return WaterType.custom;
      default:
        return WaterType.smallCup;
    }
  }

  @override
  void write(BinaryWriter writer, WaterType obj) {
    switch (obj) {
      case WaterType.smallCup:
        writer.writeByte(0);
        break;
      case WaterType.mediumCup:
        writer.writeByte(1);
        break;
      case WaterType.largeCup:
        writer.writeByte(2);
        break;
      case WaterType.bottle:
        writer.writeByte(3);
        break;
      case WaterType.custom:
        writer.writeByte(4);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WaterTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
