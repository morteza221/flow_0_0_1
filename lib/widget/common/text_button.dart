import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class MTextBtn extends StatelessWidget {
  final Function() onprossed;
  final String text;
  final IconData? beforeIcon;
  final IconData? afterIcon;
  final double? hpadding;
  final double? radius;
  final double? fontSize;
  final double? iconSize;
  final Widget? beforeWidget;
  final Widget? afterWidget;
  final FontWeight? fontWeight;
  final Color? bgColor;
  final Color? color;
  final Color? hoverColor;

  const MTextBtn({
    super.key,
    required this.onprossed,
    required this.text,
    this.beforeIcon,
    this.afterIcon,
    this.hpadding,
    this.beforeWidget,
    this.radius,
    this.fontSize,
    this.iconSize,
    this.fontWeight,
    this.bgColor, this.color, this.hoverColor, this.afterWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius ?? 0),
        onTap: onprossed,
        hoverColor: hoverColor??ThemeHelper.hover(context),
        child: Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(radius ?? 0),
          ),
          height: 36,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: hpadding ?? 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Center(
                  child: Row(
                    children: [
                      if (beforeIcon != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 12.0),
                          child: Icon(
                            beforeIcon,
                            color: ThemeHelper.icon(context),
                            size: iconSize ?? 20,
                          ),
                        ),
                      if (beforeWidget != null) beforeWidget!,
                      MText(
                        text: text,
                        color: color,
                        fontSize: fontSize ?? 14,
                        fontWeight: fontWeight ?? FontWeight.w300,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (afterIcon != null)
                  Icon(
                    afterIcon,
                    color: ThemeHelper.icon(context),
                    size: iconSize ?? 14,
                  ),if (afterWidget != null ) afterWidget!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
