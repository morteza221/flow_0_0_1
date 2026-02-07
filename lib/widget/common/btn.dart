import 'package:flow/config.dart';
import 'package:flow/theme/dark_color.dart';
import 'package:flow/theme/light_color.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MBtn extends StatelessWidget {
  final String text;
  final VoidCallback onprossed;
  final Color? backgroundColor;
  final Color? color;
  final double? radius;
  final double? hpadding;
  final double fontSize;
  final FontWeight fontWeight;
  final Widget? leading;

  /// دکمه سفارشی شده
  ///
  /// [text] متن نمایشی روی دکمه
  /// [onprossed] تابعی که هنگام کلیک روی دکمه اجرا می‌شود
  /// [backgroundColor] رنگ پس‌زمینه دکمه (پیش‌فرض: سبز #4CAF50)
  /// [color] رنگ متن دکمه (پیش‌فرض: سفید)
  /// [radius] شعاع گوشه‌های دکمه (پیش‌فرض: 15)
  const MBtn({
    super.key,
    required this.text,
    required this.onprossed,
    this.backgroundColor,
    this.color,
    this.radius,
    this.fontSize = 20,
    this.leading,
    this.fontWeight = FontWeight.w400,
    this.hpadding,
  });

  @override
  Widget build(BuildContext context) {
    bool isDarked = Get.isDarkMode;
    Color finalColor = isDarked
        ? darkColors.mainBackground
        : lightColors.mainBackground;
    return ElevatedButton(
      onPressed: onprossed,
      style: ElevatedButton.styleFrom(
        // رنگ پس‌زمینه دکمه
        backgroundColor: backgroundColor ?? ThemeHelper.mainBrand(context),
        // شکل دکمه با گوشه‌های گرد
        padding: EdgeInsets.symmetric(horizontal: hpadding ?? 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius ?? mLradius),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          MText(
            text: text,
            // رنگ متن
            color: color ?? finalColor,
            // وزن فونت
            fontWeight: fontWeight,
            // سایز فونت
            fontSize: fontSize,
          ),
          leading != null ? SizedBox(width: 10) : SizedBox.shrink(),
          leading ?? SizedBox.shrink(),
        ],
      ),
    );
  }
}
