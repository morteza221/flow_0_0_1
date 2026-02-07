import 'package:flow/theme/theme.dart';
import 'package:flow/theme/app_colors.dart';
import 'package:flow/theme/dark_color.dart';
import 'package:flow/theme/light_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ThemeHelper {
  static AppColors colors(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    return themeController.isDarkMode ? darkColors : lightColors;
  }

  static Color mainBrand(BuildContext context) => colors(context).mainBrand;
  static Color mainBackground(BuildContext context) => colors(context).mainBackground;
  static Color backgroundBoard(BuildContext context) =>
      colors(context).backgroundBoard;
  static Color mainText(BuildContext context) => colors(context).mainText;
  static Color secondText(BuildContext context) => colors(context).secondText;
  static Color border(BuildContext context) => colors(context).border;
  static Color hover(BuildContext context) => colors(context).hover;
  static Color icon(BuildContext context) => colors(context).icon;
  static Color secondBackground(BuildContext context) =>
      colors(context).secondBackground;
}