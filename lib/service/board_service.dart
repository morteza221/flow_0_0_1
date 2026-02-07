import 'dart:async';
import 'dart:convert';

import 'package:flow/config.dart';
import 'package:flow/model/board.dart';
import 'package:flow/service/auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class BoardService {
  static Future<void> create({
    required String title,
    required String visibility,
    required String teamid,
    required String backgroundId,
    String? desc,
  }) async {
    await http.post(
      Uri.parse("$url/boards"),
      body: {
        "title": title,
        "team_id": teamid.toString(),
        "background_board_id": backgroundId,
        "visibility": visibility,
      },
      headers: {...Auth.header},
    );
  }

  static Future<BoardModel> edit({
    required String boardId,
    String? title,
    String? visibility,
    String? background,
  }) async {
    // ساخت Map خالی برای JSON
    Map<String, dynamic> body = {};
    if (title != null) body["title"] = title;
    if (visibility != null) body["visibility"] = visibility;
    if (background != null) body["background_board_id"] = background;
    final r = await http.put(
      Uri.parse("$url/boards/$boardId"),
      headers: Auth.header,
      body: {...body}, // حتماً JSON encode شود
    );
    BoardModel data = BoardModel.fromJson(jsonDecode(r.body)["data"]);
    return data;
  }

  static Future<BoardModel?> show(boardId) async {
    final r = await http.get(
      Uri.parse("$url/boards/$boardId"),
      headers: Auth.header,
    );
    final data = jsonDecode(r.body)["data"];
    BoardModel board = BoardModel.fromJson(data);
    return board;
  }

  static Future<void> toggleStarred(boardId) async {
    await http.post(
      Uri.parse("$url/starred-boards/$boardId"),
      headers: Auth.header,
    );
  }

  static Future<void> archive(boardId, BuildContext context) async {
    await http.post(
      Uri.parse("$url/boards/$boardId/archive"),
      headers: Auth.header,
    );
  }

  static Future<void> restore(boardId, BuildContext context) async {
    await http.post(
      Uri.parse("$url/boards/$boardId/restore"),
      headers: Auth.header,
    );
  }

  static Future<void> delete(String boardId, BuildContext context) async {
    await http.delete(Uri.parse("$url/boards/$boardId"), headers: Auth.header);
  }
}
