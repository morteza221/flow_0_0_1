
import 'package:flow/model/card.dart';
import 'package:hive/hive.dart';

part 'list.g.dart';

@HiveType(typeId: 6)
class ListModel {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final int position;

  @HiveField(2)
  final String title;

  @HiveField(3)
  final int boardId;

  @HiveField(4)
  final DateTime? deletedAt;

  ListModel({
    required this.position,
    required this.id,
    required this.title,
    required this.boardId,
    required this.deletedAt,
  });

  factory ListModel.fromJson(Map<String, dynamic> json) {
    final a = ListModel(
      id: json['id'] is String ? int.parse(json['id']) : json['id'] as int,
      title: json['title'].toString(),
      boardId:
          json['board_id'] is int
              ? json['board_id']
              : int.parse(json['board_id'].toString()),
      position:
          json["position"] 
          != null ?
          (json["position"] is int
                  ? json["position"]
                  : int.parse(json["position"].toString()))
              : 0, // Default value when null
      deletedAt:
          json["deleted_at"] != null
              ? DateTime.parse(json['deleted_at'])
              : null,
    );

    return a;
  }

  ListModel copyWith({
    int? id,
    String? title,
    int? position,
    int? boardId,
    List<CardModel>? cards,
    DateTime? deletedAt,
  }) {
    return ListModel(
      id: id ?? this.id,
      title: title ?? this.title,
      position: position ?? this.position,
      boardId: boardId ?? this.boardId,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  @override
  String toString() {
    return 'ListModel{id: $id, title: "$title", position: $position, }';
  }
}
