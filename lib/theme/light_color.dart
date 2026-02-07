import 'package:flow/theme/app_colors.dart';
import 'package:flutter/material.dart';

class LightColors implements AppColors {
  @override
  Color get mainBackground => Color(0xFFFFFFFF); // --ds-surface

  @override
  Color get secondBackground => Color(0xFFF8F8F8); // --ds-surface-sunken

  @override
  Color get backgroundBoard => Color(0xFFFFFFFF); // --ds-surface-raised

  @override
  Color get mainText => Color(0xFF292A2E); // --ds-text

  @override
  Color get secondText => Color(0xFF505258); // --ds-text-subtle

  @override
  Color get border => Color(0xFF0B120E).withAlpha(100); // --ds-border (0B120E با 10% opacity)

  @override
  Color get hover => Color(0x0A000000); // --ds-interaction-hovered

  @override
  Color get icon => Color(0xFF292A2E); // --ds-icon

  @override
  Color get mainBrand => Color(0xFF1868DB); // --ds-text-brand
}
final AppColors lightColors = LightColors();
