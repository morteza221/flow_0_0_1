import 'package:hive/hive.dart';
part 'card.g.dart';
@HiveType(typeId: 7)
class CardModel {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String? description;

  @HiveField(3)
  final int itemListId;

  @HiveField(4)
  final int ownerId;

  @HiveField(5)
  final DateTime? startAt;

  @HiveField(6)
  final DateTime? dueAt;

  @HiveField(7)
  final int position;

  @HiveField(8)
  final DateTime? deletedAt;

  @HiveField(9)
  final bool isComplete;

  CardModel({
    required this.position,
    required this.id,
    required this.title,
    this.description,
    required this.itemListId,
    required this.ownerId,
    required this.startAt,
    required this.dueAt,
    required this.deletedAt,
    required this.isComplete,
  });

  factory CardModel.fromJson(Map<String, dynamic> json) {
    return CardModel(
      id: json['id'] as int,
      title: json['title'].toString(),
      description: json['description']?.toString(),
      itemListId: json['item_list_id'] as int,
      ownerId: (json['owner_id'] as num?)?.toInt() ?? 0,
      startAt: json['start_at'] != null
          ? DateTime.parse(json["start_at"])
          : null,
      dueAt: json['due_date'] != null ? DateTime.parse(json["due_date"]) : null,
      position: (json['position']as num?)?.toInt()??0,
      deletedAt: json["deleted_at"] != null
          ? DateTime.parse(json["deleted_at"])
          : null,
      isComplete: json["is_complete"] as bool,
    );
  }

  CardModel copyWith({
    int? id,
    String? title,
    String? description,
    int? itemListId,
    int? ownerId,
    DateTime? startAt,
    DateTime? dueDate,
    int? position,
    bool? deletedAt,
    bool? isComplete,
    bool? updateStartAt,
    bool? updatedueDate,
  }) {
    return CardModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description == null
          ? this.description
          : (description.isEmpty ? null : description),
      itemListId: itemListId ?? this.itemListId,
      ownerId: ownerId ?? this.ownerId,
      startAt: updateStartAt == true ? startAt : this.startAt,
      dueAt: updatedueDate == true ? dueDate : this.dueAt,
      position: position ?? this.position,
      deletedAt: deletedAt == null
          ? this.deletedAt
          : deletedAt
          ? DateTime.now()
          : null,
      isComplete: isComplete ?? this.isComplete,
    );
  }
}
