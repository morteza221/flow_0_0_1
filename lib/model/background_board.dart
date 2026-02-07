import 'package:hive/hive.dart';

part "./g/bg_board.g.dart";

@HiveType(typeId: 2) // typeId: 2 (بعد از ActivityModel که 1 بود)
class BackgroundBoard {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String value;

  @HiveField(3)
  final String type;

  @HiveField(4)
  final String? thumbnail;

  BackgroundBoard({
    required this.id,
    required this.name,
    required this.value,
    required this.type,
    required this.thumbnail,
  });

  factory BackgroundBoard.fromJson(Map<String, dynamic> json) {
    return BackgroundBoard(
      id: json['id'] as int,
      name: json['name'].toString(),
      value: json['value'].toString(),
      type: json['type'].toString(),
      thumbnail: json['thumbnail']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'value': value,
      'type': type,
      'thumbnail': thumbnail,
    };
  }
}
