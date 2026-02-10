import 'dart:async';
import 'dart:convert';

import 'package:flow/config.dart';
import 'package:flow/model/list.dart';
import 'package:flow/service/auth.dart';
import 'package:flow/utils/dd.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ListService {
  static Future<void> create(int boardId,String title) async {
    try {

     final r= await http.post(
        Uri.parse("$url/lists"),
        body: {"board_id": boardId.toString(), "title": title},
        headers: Auth.header,
      );
      ListModel data=ListModel.fromJson(jsonDecode(r.body)["list"]);
      dd(data);
      // Get.find<MainController>().addOrUpdateList(data);
    } catch (e) {
      throw "create list failed. $e";
    }
  }

  static Future<void> edit(String listId,String newtitle) async {
    await http.put(
      Uri.parse("$url/lists/$listId"),
      body: {"title": newtitle.toString()},
      headers: Auth.header,
    );
  }

  static Future<void> archived(String listId) async {
  final r=  await http.post(
      Uri.parse("$url/lists/$listId/archive"),
      headers: Auth.header,
    );
    dd(r.statusCode);
  }

  static Future<void> restore(String listId) async {
  final r=  await http.post(
      Uri.parse("$url/lists/$listId/restore"),
      headers: Auth.header,
    );
      dd(r.statusCode);
  }

  static Future<void> delete(String listId) async {
 await http.delete(Uri.parse("$url/lists/$listId"), headers: Auth.header);
  }
}
