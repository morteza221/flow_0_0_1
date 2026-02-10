// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'card_member.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CardMemberModelAdapter extends TypeAdapter<CardMemberModel> {
  @override
  final int typeId = 7;

  @override
  CardMemberModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CardMemberModel(
      id: fields[0] as int,
      name: fields[1] as String,
      memberId: fields[2] as int,
      cardId: fields[3] as int,
      joinedAt: fields[4] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, CardMemberModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.memberId)
      ..writeByte(3)
      ..write(obj.cardId)
      ..writeByte(4)
      ..write(obj.joinedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CardMemberModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
