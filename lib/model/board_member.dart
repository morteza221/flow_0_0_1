import 'package:hive/hive.dart';
part 'board_member.g.dart';

@HiveType(typeId: 5)
class BoardMemberModel {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String image;

  @HiveField(3)
  final int boardId;

  @HiveField(4)
  final int userId;

  @HiveField(5)
  final String role;

  @HiveField(6)
  final DateTime? joinedAt;

  BoardMemberModel({
    required this.name,
    required this.image,
    required this.id,
    required this.boardId,
    required this.userId,
    required this.role,
    required this.joinedAt,
  });

  BoardMemberModel withCopy(String? role) {
    return BoardMemberModel(
      id: id,
      boardId: boardId,
      userId: userId,
      role: role ?? this.role,
      joinedAt: joinedAt,
      name: name,
      image: image,
    );
  }

  factory BoardMemberModel.fromJson(Map<String, dynamic> json) {
    return BoardMemberModel(
      id: json["id"] as int,
      boardId: json["board_id"] as int,
      userId: json["user_id"] as int,
      role: json["role"].toString(),
      joinedAt:
          (json["joined_at"]) != null
              ? DateTime.parse(json["joined_at"])
              : null,
      name: json["user_name"].toString(),
      image: json["user_image"].toString(),
    );
  }
}
