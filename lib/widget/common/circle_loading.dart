import 'package:flow/theme/theme_helper.dart';
import 'package:flutter/material.dart';

class MLoading extends StatelessWidget {
  final double size;
  final Color? color;
  const MLoading({super.key,  this.size=30, this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: size,
        width: size,
        child: CircularProgressIndicator(
          color:color?? ThemeHelper.mainBrand(context),
          strokeWidth: 1.5,
        ),
      ),
    );
  }
}
