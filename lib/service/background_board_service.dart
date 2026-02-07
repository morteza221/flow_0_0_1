// hive_background_board_service.dart
import 'dart:convert';
import 'package:flow/config.dart';
import 'package:flow/model/background_board.dart';
import 'package:flow/service/auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;

class BgBoardService {
  static final Box<BackgroundBoard> _box = Hive.box("bg");

  static Future<void> handleDate() async {
    if (_box.values.isEmpty) {
      await fetch();
    }
  }

  /// بارگیری از سرور
  static Future<void> fetch() async {
    final response = await http.get(
      Uri.parse("$url/background-boards"),
      headers: Auth.header,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data'] as List;
      final backgrounds = data
          .map((item) => BackgroundBoard.fromJson(item))
          .toList();

      // ذخیره در Hive
      for (var bg in backgrounds) {
        await addBg(bg);
      }
    } else {
      throw Exception('Server error: ${response.statusCode}');
    }
  }

  static Future<void> addBg(BackgroundBoard bg) async {
    await _box.put(bg.id, bg);
  }

  static List<BackgroundBoard> getAll() {
    return _box.values.toList();
  }

  static List<BackgroundBoard> getAllColors() {
    return _box.values.where((bg) => bg.type == "color").toList();
  }

  static List<BackgroundBoard> getAllGradient() {
    return _box.values.where((bg) => bg.type == "gradient").toList();
  }
}
