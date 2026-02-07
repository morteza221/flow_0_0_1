import 'dart:convert';

import 'package:flow/config.dart';
import 'package:flow/service/auth.dart';
import 'package:flow/utils/dd.dart';
import 'package:http/http.dart' as http;

class BoardMemberService {
  static Future<void> addMember(String boardId, String memberId) async {
    dd("card :$boardId memeber:$memberId");
    final r = await http.post(
      Uri.parse("$url/boards/$boardId/members"),
      body: {"user_id": memberId, "role": "member"},
      headers: Auth.header,
    );
    dd(r.statusCode);
    dd(jsonDecode(r.body));
  }

  static Future<void> update(String boardId, String memberId,String role) async {
    dd("card :$boardId memeber:$memberId role : $role");
    try {
          final r = await http.put(
      Uri.parse("$url/boards/$boardId/members/$memberId"),
      body: {"role": role,},
      headers: Auth.header,
    );
    dd(r.statusCode);
    dd(jsonDecode(r.body));
    } catch (e) {
      dd(e);
    }

  }

  static Future<void> removeMember({
    required String teamId,
    required String memberId,
  }) async {
    dd("print card :$teamId memeber:$memberId");
    final r = await http.delete(
      Uri.parse("$url/boards/$teamId/members/$memberId"),
      // body: {"member_id": memberId},
      headers: Auth.header,
    );
    dd("print ${r.statusCode}");
  }
}
