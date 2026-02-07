import 'package:flutter/material.dart';

Gradient? parseGradient(String gradientStyle) {
  try {
    // تبدیل "linear-gradient(135deg, #1868DB, #357DE8)" به Gradient
    final colors = RegExp(r'#([0-9A-Fa-f]{6})')
        .allMatches(gradientStyle)
        .map((match) => Color(int.parse('0xFF${match.group(1)}')))
        .toList();
    
    return LinearGradient(colors: colors);
  } catch (e) {
    return null;
  }
}