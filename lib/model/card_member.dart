

import 'package:hive/hive.dart';
part 'card_member.g.dart';

@HiveType(typeId:7)
class CardMemberModel {
  @HiveField(0)
  final int id;
  
  @HiveField(1)
  final String name;
  
  @HiveField(2)
  final int memberId;
  
  @HiveField(3)
  final int cardId;
  
  @HiveField(4)
  final DateTime? joinedAt;

  CardMemberModel({
    required this.id,
    required this.name,
    required this.memberId,
    required this.cardId,
    required this.joinedAt,
  });
  
  factory CardMemberModel.fromJson(Map<String, dynamic> json) {
    return CardMemberModel(
      id: json["id"]as int,
      memberId: json["member_id"]as int,
      cardId: json["card_id"]as int,
      joinedAt: json["joined_at"] != null
          ? DateTime.parse(json['joined_at'])
          : null, 
      name: json["user_name"].toString(),
    );
  }
}