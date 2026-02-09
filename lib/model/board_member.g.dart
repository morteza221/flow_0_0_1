// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'board_member.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BoardMemberModelAdapter extends TypeAdapter<BoardMemberModel> {
  @override
  final int typeId = 5;

  @override
  BoardMemberModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BoardMemberModel(
      name: fields[1] as String,
      image: fields[2] as String,
      id: fields[0] as int,
      boardId: fields[3] as int,
      userId: fields[4] as int,
      role: fields[5] as String,
      joinedAt: fields[6] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, BoardMemberModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.image)
      ..writeByte(3)
      ..write(obj.boardId)
      ..writeByte(4)
      ..write(obj.userId)
      ..writeByte(5)
      ..write(obj.role)
      ..writeByte(6)
      ..write(obj.joinedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BoardMemberModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
