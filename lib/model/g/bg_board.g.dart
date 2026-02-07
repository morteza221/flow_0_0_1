// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../background_board.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BackgroundBoardAdapter extends TypeAdapter<BackgroundBoard> {
  @override
  final int typeId = 2;

  @override
  BackgroundBoard read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BackgroundBoard(
      id: fields[0] as int,
      name: fields[1] as String,
      value: fields[2] as String,
      type: fields[3] as String,
      thumbnail: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, BackgroundBoard obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.value)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.thumbnail);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BackgroundBoardAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
