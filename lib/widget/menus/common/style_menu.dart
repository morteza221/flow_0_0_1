import 'package:flow/config.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flutter/material.dart';


class StyleMenu extends StatelessWidget {
  final Widget column;
  final double? hpadding;
  final double? wpadding;
  final double? height;
  final double? width;
  final double? marginT;
  final double? marginR;
  final double? marginL;
  final double? marginB;
  final Color? backgroundColor;
  final MainAxisAlignment? mainAxisAlignment;
  final bool dynamicHeight; // افزودن پرچم برای ارتفاع دینامیک
  final bool showBorder; // افزودن پرچم برای ارتفاع دینامیک

  const StyleMenu({
    super.key,
    required this.column,
    this.hpadding,
    this.wpadding,
    this.height,
    this.width,
    this.marginT,
    this.marginR,
    this.marginL,
    this.marginB,
    this.mainAxisAlignment,
    this.dynamicHeight = false, this.showBorder=true, this.backgroundColor, // پیش‌فرض غیرفعال
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    double marginRight() {
      double margin = 0.5102 * screenWidth - 206.12;
      return margin.clamp(0, 100);
    }

    // محتوای اصلی
    Widget menuContent = Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(mLradius),
      color:backgroundColor?? ThemeHelper.mainBackground(context),
      child: Container(
        decoration: BoxDecoration(border:showBorder? Border.all(width: 0.6,color: ThemeHelper.border(context)):null,borderRadius: BorderRadius.circular(mLradius)),
        width: width ?? 304,
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: wpadding ?? mMpadding,
            horizontal: hpadding ?? mLpadding,
          ),
          child: dynamicHeight 
              ? column // اگر دینامیک است، بدون محدودیت ارتفاع
              : SizedBox(
                  height: height,
                  child: column,
                ),
        ),
      ),
    );

    return Row(
      mainAxisAlignment: mainAxisAlignment ?? MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.only(
            top: marginT ?? 45,
            right: marginR ?? marginRight(),
            bottom: marginB ?? 0,
            left: marginL ?? 0,
          ),
          child: menuContent,
        ),
      ],
    );
  }
}