
import 'package:flow/config.dart';
import 'package:flow/service/auth.dart';
import 'package:flow/utils/dd.dart';
import 'package:http/http.dart' as http;

class TeamMemberService {
  static Future<void> addMember(String teamId, String memberId) async {
  final r= await http.post(
      Uri.parse("$url/team-members"),
      body: {"member_id": memberId, "role": "member", "team_id": teamId},
      headers: Auth.header,
    );
    dd(r.statusCode);
  }

  static Future<void> update(
    String teamId,
    String memberId,
    String role,
  ) async {
       await http.put(
        Uri.parse("$url/team-members/$teamId"),
        body: {"role": role,"member_id":memberId},
        headers: Auth.header,
      );

  }

  static Future<void> removeMember({
    required String teamId,
    required String memberId,
  }) async {
 await http.delete(
      Uri.parse("$url/team-members/$teamId/?member_id=$memberId"),
      headers: Auth.header,
    );
  }

}
