import 'dart:async';
import 'dart:convert';

import 'package:flow/config.dart';
import 'package:flow/model/board.dart';
import 'package:flow/utils/dd.dart';
import 'package:flow/model/team.dart';
import 'package:flow/service/auth.dart';
import 'package:http/http.dart' as http;

class TeamService {
  static int lastTimestamp = 0; // این خط رو اضافه کن بالای کلاس

  static Timer? timer;
 static Future<Map<String, dynamic>> indexWithBoards() async {
    final r = await http.get(Uri.parse("$url/teams"), headers: Auth.header);
    final data = jsonDecode(r.body)['data'];

    lastTimestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return {
      'teams': (data['teams'] as List)
          .map((i) => TeamModel.fromJson(i))
          .toList(),
      'boards': (data['boards'] as List)
          .map((i) => BoardModel.fromJson(i))
          .toList(),
    };
  }


  static Future<TeamModel> create(name, desc, ispublic) async {
    final r = await http.post(
      Uri.parse("$url/teams"),
      body: {"name": name, "description": desc, "is_public": "0"},
      headers: Auth.header,
    );
    dd(r.statusCode);
    dd(json.decode(r.body));
    return TeamModel.fromJson(jsonDecode(r.body)["data"]);
  }

  static Future<TeamModel> show(teamid) async {
    final r = await http.get(
      Uri.parse("$url/teams/$teamid"),
      headers: Auth.header,
    );
    final TeamModel team = TeamModel.fromJson(jsonDecode(r.body)['data']);
    return team;
  }

  static Future<TeamModel> update({
    required TeamModel team,
    String? name,
    String? desc,
    required bool isPublic,
  }) async {
    final r = await http.put(
      Uri.parse("$url/teams/${team.id}"),
      body: {
        "name": name ?? team.name,
        "description": desc ?? team.description,
        "is_public": isPublic ? "1" : "0",
      },
      headers: Auth.header,
    );
    dd(jsonDecode(r.body));
    final data = jsonDecode(r.body);

    TeamModel newTeam = TeamModel.fromJson(data["data"]);
    return newTeam;
  }

  static Future<void> delete(teamid) async {
    await http.delete(Uri.parse("$url/teams/$teamid"), headers: Auth.header);
  }
}
