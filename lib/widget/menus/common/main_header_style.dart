import 'package:flow/theme/theme_helper.dart';
import 'package:flutter/material.dart';

class MainHeaderStyle extends StatelessWidget {
  final Widget row;
  final Color? bgColor;
  final double? height;
  final double? hpadding;
  const MainHeaderStyle({super.key, required this.row, this.bgColor,  this.height, this.hpadding});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
        height:height?? 48,
        width: double.infinity,
      child: Material(
        color:bgColor?? ThemeHelper.mainBackground(context),
        child: Padding(
          padding:  EdgeInsets.symmetric(horizontal:hpadding?? 18),
          child: row,
        ),
      ),
    );
  }
}
