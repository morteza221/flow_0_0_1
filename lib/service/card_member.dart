
import 'package:flow/config.dart';
import 'package:flow/service/auth.dart';
import 'package:http/http.dart' as http;

class CardMemberService {
  static Future<void> addMember({
    required String cardId,
    required String memberId,
  }) async {
    final r = await http.post(
      Uri.parse("$url/card-members"),
      body: {"card_id": cardId, "member_id": memberId},
      headers: Auth.header,
    );

  }

  static Future<void> removeMember({
    required String cardId,
    required String memberId,
  }) async {
    final r = await http.delete(
      Uri.parse("$url/card-members/$cardId"),
      body: {"member_id": memberId},
      headers: Auth.header,
    );

  }
}
