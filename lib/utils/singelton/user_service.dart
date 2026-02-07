import 'dart:convert';

import 'package:flow/model/user.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  static UserService get to => Get.find();

  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();

  static SharedPreferences? _prefs;
  UserModel? currentUser;

  // متد init جدید
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  bool get isLoggedIn => currentUser != null;
  String? get token => currentUser?.token;
  String? get name => currentUser?.name;

  Future<void> login(UserModel user) async {
    currentUser = user;
    await _saveUser(user);
  }

  Future<void> logout() async {
    currentUser = null;
    await _prefs?.remove('user');
  }

  Future<void> loadUser() async {
    final userData = _prefs?.getString('user');
    if (userData != null) {
      final userMap = Map<String, dynamic>.from(jsonDecode(userData));
      currentUser = UserModel.fromJson(userMap);
    }
  }

 static Future<void> _saveUser(UserModel user) async {
    await _prefs?.setString('user', jsonEncode(user.toJson()));
  }
}
