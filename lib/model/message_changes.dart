import 'package:flow/model/message.dart';

class MessageChangesModel {
  final List<MessageModel> messages;
  final List<int> deletedMessages;
  final int syncToken;

  MessageChangesModel({
    required this.messages,
    required this.deletedMessages,
    required this.syncToken,
  });

  factory MessageChangesModel.fromJson(Map<String, dynamic> json) {
    return MessageChangesModel(
      messages: (json['messages'] as List<dynamic>? ?? [])
          .map((msg) => MessageModel.fromJson(msg as Map<String, dynamic>))
          .toList(),
      deletedMessages: (json['deleted_messages'] as List<dynamic>? ?? [])
          .map((id) => id as int)
          .toList(),
      syncToken: json['sync_token'] as int,
    );
  }

  bool get hasChanges => messages.isNotEmpty || deletedMessages.isNotEmpty;
}