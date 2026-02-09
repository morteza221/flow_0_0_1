import 'package:hive/hive.dart';
part 'message.g.dart';

@HiveType(typeId: 9)
class MessageModel {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String type; // 'text', 'file', etc.

  @HiveField(2)
  final String content;

  @HiveField(3)
  final int senderId;

  @HiveField(4)
  final int cardId;

  @HiveField(5)
  final int? activityId;

  @HiveField(6)
  final bool isEdited;

  @HiveField(7)
  final String senderName;

  @HiveField(8)
  final String? senderImage;

  @HiveField(9)
  final DateTime createdAt;

  @HiveField(10)
  final DateTime updatedAt;

  MessageModel({
    required this.id,
    required this.type,
    required this.content,
    required this.senderId,
    required this.cardId,
    this.activityId,
    required this.isEdited,
    required this.senderName,
    this.senderImage,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as int,
      type: json['type'] ?? 'text',
      content: json['content'] ?? '',
      senderId: json['sender_id'] as int,
      cardId: json['card_id'] as int,
      activityId: json['activity_id'] as int?,
      isEdited: (json['is_edited'] as int?) == 1,
      senderName: json['sender_name'] ?? '',
      senderImage: json['sender_image'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'content': content,
      'sender_id': senderId,
      'card_id': cardId,
      'activity_id': activityId,
      'is_edited': isEdited ? 1 : 0,
      'sender_name': senderName,
      'sender_image': senderImage,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  MessageModel copyWith({
    int? id,
    String? type,
    String? content,
    int? senderId,
    int? cardId,
    int? activityId,
    bool? isEdited,
    String? senderName,
    String? senderImage,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MessageModel(
      id: id ?? this.id,
      type: type ?? this.type,
      content: content ?? this.content,
      senderId: senderId ?? this.senderId,
      cardId: cardId ?? this.cardId,
      activityId: activityId ?? this.activityId,
      isEdited: isEdited ?? this.isEdited,
      senderName: senderName ?? this.senderName,
      senderImage: senderImage ?? this.senderImage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MessageModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
