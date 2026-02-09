// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_members.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TeamMemberModelAdapter extends TypeAdapter<TeamMemberModel> {
  @override
  final int typeId = 3;

  @override
  TeamMemberModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TeamMemberModel(
      name: fields[3] as String,
      id: fields[0] as int,
      teamid: fields[1] as int,
      userid: fields[2] as int,
      role: fields[4] as String,
      status: fields[5] as String,
      joinedAt: fields[6] as DateTime,
      lastActivityAt: fields[7] as DateTime,
      createAt: fields[8] as DateTime,
      updatedAt: fields[9] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, TeamMemberModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.teamid)
      ..writeByte(2)
      ..write(obj.userid)
      ..writeByte(3)
      ..write(obj.name)
      ..writeByte(4)
      ..write(obj.role)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.joinedAt)
      ..writeByte(7)
      ..write(obj.lastActivityAt)
      ..writeByte(8)
      ..write(obj.createAt)
      ..writeByte(9)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeamMemberModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
