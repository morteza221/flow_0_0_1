  // تابع کمکی برای تبدیل رنگ
import 'package:flutter/material.dart';

Color parseColor(String colorValue) {
  try {
    return Color(int.parse(colorValue.replaceAll('#', '0xFF')));
  } catch (e) {
    return Colors.blue;
  }
}