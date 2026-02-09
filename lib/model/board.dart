import 'package:hive/hive.dart';

import 'background_board.dart';
part 'board.g.dart';

@HiveType(typeId: 4)
class BoardModel {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String visibility;

  @HiveField(3)
  final int teamId;

  @HiveField(4)
  final int creatorId;

  @HiveField(5)
  final String? role;

  @HiveField(6)
  final bool? isStarred;

  @HiveField(7)
  final BackgroundBoard background;

  @HiveField(8)
  final DateTime updateAt;

  @HiveField(9)
  final DateTime? deletedAt;

  BoardModel({
    this.role,
    required this.isStarred,
    required this.id,
    required this.title,
    required this.visibility,
    required this.background,
    required this.teamId,
    required this.creatorId,
    required this.updateAt,
    required this.deletedAt,
  });

  factory BoardModel.fromJson(Map<String, dynamic> json) {
    return BoardModel(
      id: json['id'] as int,
      title: json['title'].toString(),
      visibility: json['visibility'].toString(),
      teamId: json['team_id'] as int,
      creatorId: json['creator_id'] as int,
      isStarred: json['is_starred'] as bool,
      background: BackgroundBoard.fromJson(json['background']),
      role: json["role_user"].toString(),
      updateAt: DateTime.parse(json["updated_at"]),
      deletedAt:
          json["deleted_at"] != null
              ? DateTime.parse(json["deleted_at"])
              : null,
    );
  }

  BoardModel copyWith({
    String? title,
    String? visibility,
    bool? isStarred,
    BackgroundBoard? background,
    String? role,
    DateTime? deletedAt,
  }) {
    return BoardModel(
      id: id,
      title: title ?? this.title,
      visibility: visibility ?? this.visibility,
      teamId: teamId,
      creatorId: creatorId,
      role: role ?? this.role,
      isStarred: isStarred ?? this.isStarred,
      background: background ?? this.background,
      updateAt: updateAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'visibility': visibility,
      'background': background.toJson(),
      'team_id': teamId,
      'creator_id': creatorId,
      'is_starred': isStarred,
      'role_user': role,
      "update_at": updateAt.toIso8601String(),
    };
  }
}
