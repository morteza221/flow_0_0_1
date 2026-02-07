import 'package:flutter/material.dart';
import 'package:get/get.dart';
// import 'package:hive_flutter/adapters.dart';

class ThemeController extends GetxController {
  var themeMode = ThemeMode.system.obs;
  // late Box _themeBox;

  @override
  void onInit() async {
    super.onInit();
    // await Hive.initFlutter();
    // _themeBox = await Hive.openBox('themeBox');
    _loadTheme();
  }

  void _loadTheme() {
    // String? savedTheme = _themeBox.get('theme');
    // if (savedTheme != null) {
      // if (savedTheme == 'light') {
      //   themeMode.value = ThemeMode.light;
      // } else if (savedTheme == 'dark') {
      //   themeMode.value = ThemeMode.dark;
      // }
      Get.changeThemeMode(themeMode.value);
    // }
  }

  void setThemeMode(ThemeMode mode) {
    themeMode.value = mode;
    Get.changeThemeMode(mode);
    
    // ذخیره در باکس
    if (mode == ThemeMode.light) {
      // _themeBox.put('theme', 'light');
    } else if (mode == ThemeMode.dark) {
      // _themeBox.put('theme', 'dark');
    } else {
      // _themeBox.put('theme', 'system');
    }
  }
  
  bool get isDarkMode {
    if (themeMode.value == ThemeMode.system) {
      return Get.isPlatformDarkMode;
    }
    return themeMode.value == ThemeMode.dark;
  }
}