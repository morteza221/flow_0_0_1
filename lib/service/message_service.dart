import 'dart:convert';

import 'package:flow/config.dart';
import 'package:flow/model/message.dart';
import 'package:flow/service/auth.dart';
import 'package:flow/utils/dd.dart';
import 'package:http/http.dart' as http;

class MessageService {
  static Future<MessageModel> create(cardId, message) async {
    final r = await http.post(
      Uri.parse("$url/messages"),
      body: {"card_id": cardId.toString(), "content": message},
      headers: Auth.header,
    );
    dd(jsonDecode(r.body));
    dd((r.statusCode));
    MessageModel m = MessageModel.fromJson(jsonDecode(r.body)["data"]);
    return m;
  }

  static Future<void> edit({required String id, String? content}) async {
    dd("p");
    final r = await http.put(
      Uri.parse("$url/messages/$id"),
      body: {"content": content},
      headers: Auth.header,
    );
    dd(r.statusCode);
  }

  static Future<void> delete(messageId) async {
    final r = await http.delete(
      Uri.parse("$url/messages/${int.parse(messageId)}"),
      headers: Auth.header,
    );
    dd(r.statusCode);
  }
}
