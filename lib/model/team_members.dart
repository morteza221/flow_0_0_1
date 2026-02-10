import 'package:hive/hive.dart';
part 'team_members.g.dart';

@HiveType(typeId: 2)
class TeamMemberModel {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final int teamid;

  @HiveField(2)
  final int userid;

  @HiveField(3)
  final String name;

  @HiveField(4)
  final String role;

  @HiveField(5)
  final String status;

  @HiveField(6)
  final DateTime joinedAt;

  @HiveField(7)
  final DateTime lastActivityAt;

  @HiveField(8)
  final DateTime createAt;

  @HiveField(9)
  final DateTime updatedAt;

  TeamMemberModel({
    required this.name,
    required this.id,
    required this.teamid,
    required this.userid,
    required this.role,
    required this.status,
    required this.joinedAt,
    required this.lastActivityAt,
    required this.createAt,
    required this.updatedAt,
  });

  //easy update
  TeamMemberModel copyWith() {
    return TeamMemberModel(
      id: id,
      teamid: teamid,
      userid: userid,
      role: role,
      status: status,
      joinedAt: joinedAt,
      lastActivityAt: lastActivityAt,
      createAt: createAt,
      updatedAt: updatedAt,
      name: name,
    );
  }

  factory TeamMemberModel.fromJson(Map<String, dynamic> json) {
    return TeamMemberModel(
      id: json['id'] as int,
      teamid: json['team_id'] as int,
      userid: json['user_id'] as int,
      role: json['role'].toString(),
      status: json['status'].toString(),
      joinedAt: DateTime.parse(json['created_at'] ?? DateTime.now().toString()),
      lastActivityAt: DateTime.parse(
        json['last_activity_at'] ?? DateTime.now().toString(),
      ),
      createAt: DateTime.parse(json['create_at'] ?? DateTime.now().toString()),
      updatedAt: DateTime.parse(json['update_at'] ?? DateTime.now().toString()),
      name: json["name"].toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'team_id': teamid,
      'user_id': userid,
      'role': role,
      'status': status,
      'joined_at': joinedAt,
      'last_activity_at': lastActivityAt,
      'create_at': createAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
