import 'package:flow/theme/theme_helper.dart';
import 'package:flutter/material.dart';

class MText extends StatelessWidget {
  final String text;
  final Color? color;
  final FontWeight fontWeight;
  final double fontSize;
  final double height;
  final double letterSpacing;
  final TextDecoration decoration;
  final Color? decorationColor;
  final TextDecorationStyle decorationStyle;
  final double decorationThickness;
  final TextOverflow overflow;
  final int? maxLines;
  final bool softWrap;
  final TextAlign textAlign;
  final String? fontFamily;
  final double opacity;

  const MText({
    super.key,
    required this.text,
    this.fontWeight = FontWeight.w300,
    this.fontSize = 14,
    this.textAlign = TextAlign.left,
    this.height = 0,
    this.color,
    this.letterSpacing = 0,
    this.decoration = TextDecoration.none,
    this.decorationColor,
    this.decorationStyle = TextDecorationStyle.solid,
    this.decorationThickness = 1,
    this.overflow = TextOverflow.clip,
    this.maxLines,
    this.softWrap = true,
    this.fontFamily = "Shabnam",  this.opacity=1,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(textDirection: TextDirection.rtl,
      child: Opacity(
        opacity: opacity,
        child: Text(
          text,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
          softWrap: softWrap,
          style: _buildTextStyle(context),
        ),
      ),
    );
  }

  /// ساخت استایل متن
  TextStyle _buildTextStyle(context ) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      color: color??ThemeHelper.mainText(context),
      letterSpacing: letterSpacing,
      decoration: decoration,
      decorationColor: decorationColor??ThemeHelper.mainText(context),
      decorationStyle: decorationStyle,
      decorationThickness: decorationThickness,
    );
  }
}