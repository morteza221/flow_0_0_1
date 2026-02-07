import 'package:flow/theme/app_colors.dart';
import 'package:flutter/material.dart';

class DarkColors implements AppColors {
  @override
  Color get mainBackground => Color(0xFF1D2125); // مشابه قبلی

  @override
  Color get secondBackground => Color(0xFF2F3337) ; // افزایش 18 واحد; // تاریک‌تر از mainBackground

  @override
  Color get backgroundBoard => Color(0xFF22272B); // مشابه قبلی

  @override
  Color get mainText => Color(0xFFDEE4EA); // رنگ متن روشن برای تم تاریک

  @override
  Color get secondText => Color(0xFF8C9BAB); // --ds-text-subtle در تم تاریک

  @override
  Color get border => Color(0xFF3D474F); // مشابه قبلی

  @override
  Color get hover => Color(0x14A1BDD9); // مشابه قبلی

  @override
  Color get icon => Color(0xFFDEE4EA); // آیکون‌ها روشن در تم تاریک

  @override
  Color get mainBrand => Color(0xFF579DFF); // --ds-text-brand در تم تاریک
}
final AppColors darkColors = DarkColors();
