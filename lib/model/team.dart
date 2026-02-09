import 'package:hive/hive.dart';
part 'team.g.dart';

@HiveType(typeId: 2)
class TeamModel {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String description;
  @HiveField(3)
  final int ownerId;
  @HiveField(4)
  final String logo;
  @HiveField(5)
  final String slug;
  @HiveField(6)
  final String isPublic;
  @HiveField(7)
  final String roleUser;
  @HiveField(8)
  final DateTime updateAt;
  @HiveField(9)
  TeamModel({
    required this.roleUser,
    required this.id,
    required this.name,
    required this.description,
    required this.ownerId,
    required this.logo,
    required this.slug,
    required this.isPublic,
    required this.updateAt,
  });

  factory TeamModel.fromJson(Map<String, dynamic> json) {
    return TeamModel(
      id: json['id'] as int,
      name: json['name'].toString(),
      description: json['description'].toString(),
      ownerId: json['owner_id'] as int,
      logo: json['logo'].toString(),
      slug: json['slug'].toString(),
      isPublic: json['is_public'].toString(),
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
    };
  }

  TeamModel copyWith({
    String? name,
    String? description,
    String? isPublic,
    String? roleUser,
    DateTime? updateAt,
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
      updateAt: updateAt ?? this.updateAt,
    );
  }
}
