// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

part of 'credit_card_model.dart';

class CreditCardModelAdapter extends TypeAdapter<CreditCardModel> {
  @override
  final int typeId = 2;

  @override
  CreditCardModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CreditCardModel(
      id: fields[0] as String,
      name: fields[1] as String,
      bank: fields[2] as String?,
      color: fields[3] as String,
      lastDigits: fields[4] as String?,
      dueDay: fields[5] as int,
      closingDays: (fields[6] as Map).cast<String, int>(),
      defaultClosingDay: fields[7] as int,
      createdAt: fields[8] as DateTime,
      creditLimit: fields[9] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, CreditCardModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.bank)
      ..writeByte(3)
      ..write(obj.color)
      ..writeByte(4)
      ..write(obj.lastDigits)
      ..writeByte(5)
      ..write(obj.dueDay)
      ..writeByte(6)
      ..write(obj.closingDays)
      ..writeByte(7)
      ..write(obj.defaultClosingDay)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.creditLimit);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreditCardModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
