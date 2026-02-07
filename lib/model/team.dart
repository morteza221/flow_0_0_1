import 'board.dart';

class TeamModel {
  final int id;
  final String name;
  final String description;
  final int ownerId;
  final String logo;
  final String slug;
  final String isPublic;
  final String roleUser;
  final List<BoardModel> boards;
  final DateTime updateAt;

  TeamModel({
    required this.roleUser,
    required this.id,
    required this.name,
    required this.description,
    required this.ownerId,
    required this.logo,
    required this.slug,
    required this.isPublic,
    required this.boards,
    required this.updateAt,
  });

  factory TeamModel.fromJson(Map<String, dynamic> json) {
    return TeamModel(
      id: json['id']as int,
      name: json['name'].toString(),
      description: json['description'].toString(),
      ownerId: json['owner_id']as int,
      logo: json['logo'].toString(),
      slug: json['slug'].toString(),
      isPublic: json['is_public'].toString(),
      boards:
          (json['boards'] as List?)
              ?.map((board) => BoardModel.fromJson(board))
              .toList() ??
          [],
      roleUser: json['role_user'].toString(),
      updateAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'owner_id': ownerId,
      'logo': logo,
      'slug': slug,
      'is_public': isPublic,
      'role_user': roleUser,
      "update_at": updateAt.toIso8601String(),
      'boards': boards.map((board) => board.toJson()).toList(),
    };
  }

  TeamModel copyWith({
    String? name,
    String? description,
    String? isPublic,
    String? roleUser,
    DateTime? updateAt,
    List<BoardModel>? boards,
  }) {
    return TeamModel(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      ownerId: ownerId,
      logo: logo,
      slug: slug,
      isPublic: isPublic ?? this.isPublic,
      roleUser: roleUser ?? this.roleUser,
      boards: boards ?? this.boards,
      updateAt: updateAt ?? this.updateAt,
    );
  }
}
