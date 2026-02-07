import 'package:flow/config.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/common/circle_loading.dart';
import 'package:flutter/material.dart';

class MIcon extends StatelessWidget {
  final IconData icon;
  final Function()? ontap;
  final double sizeHBox;
  final double sizeWBox;
  final double sizeIcon;
  final double? radius;
  final double? loadingSize;
  final Color? bgColor;
  final Color? color;
  final bool? isLoading;
  const MIcon({
    super.key,
    required this.icon,
    required this.ontap,
    this.sizeHBox = 32,
    this.sizeWBox = 32,
    this.sizeIcon = 20,
    this.radius,
    this.bgColor,
    this.isLoading = false,
    this.loadingSize,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(radius ?? mSradius),
      hoverColor: ThemeHelper.hover(context),
      onTap: ontap,
      child: Ink(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(radius ?? mSradius),
        ),
        height: sizeHBox,
        width: sizeWBox,
        child: isLoading ?? false
            ? MLoading(size: loadingSize ?? 16)
            : Icon(
                icon,
                size: sizeIcon,
                color: color ?? ThemeHelper.icon(context),
              ),
      ),
    );
  }
}
