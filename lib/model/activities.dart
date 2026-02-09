import 'package:hive/hive.dart';
part 'activities.g.dart';
@HiveType(typeId: 9) // typeId: 1 (بعد از Team که 0 بود)
class ActivityModel {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final int boardId;

  @HiveField(2)
  final int cardId;

  @HiveField(3)
  final int userId;

  @HiveField(4)
  final int messageId;

  @HiveField(5)
  final String description;

  @HiveField(6)
  final String type;

  @HiveField(7)
  final String username;

  @HiveField(8)
  final String userimage;

  @HiveField(9)
  final DateTime? createdAt;

  ActivityModel({
    required this.id,
    required this.boardId,
    required this.cardId,
    required this.userId,
    required this.messageId,
    required this.description,
    required this.type,
    required this.username,
    required this.userimage,
    required this.createdAt,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      id: (json["id"] as num?)?.toInt() ?? 0,
      boardId: (json["board_id"] as num?)?.toInt() ?? 0,
      cardId: (json["card_id"] as num?)?.toInt() ?? 0,
      userId: (json["message_id"] as num?)?.toInt() ?? 0,
      messageId: (json["board_id"] as num?)?.toInt() ?? 0,
      description: json["description"].toString(),
      type: json["type"].toString(),
      username: json["user_name"].toString(),
      userimage: json["user_image"].toString(),
      createdAt: json["created_at"] != null
          ? DateTime.parse(json["created_at"])
          : null,
    );
  }

  // اضافه کردن toJson برای کامل بودن
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'board_id': boardId,
      'card_id': cardId,
      'user_id': userId,
      'message_id': messageId,
      'description': description,
      'type': type,
      'user_name': username,
      'user_image': userimage,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
