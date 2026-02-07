import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class MTextBtn extends StatelessWidget {
  final Function() onprossed;
  final String text;
  final IconData? beforeIcon;
  final IconData? afterIcon;
  final double? hpadding;
  final Widget? beforeWidget;
  const MTextBtn({
    super.key,
    required this.onprossed,
    required this.text,
    this.beforeIcon,
    this.afterIcon,
    this.hpadding,
    this.beforeWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: InkWell(
        onTap: onprossed,
        hoverColor: ThemeHelper.hover(context),
        child: SizedBox(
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
                            size: 20,
                          ),
                        ),
                      if (beforeWidget != null) beforeWidget!,
                      MText(
                        text: text,
                        fontSize: 14,
                        fontWeight: FontWeight.w300,
                      ),
                    ],
                  ),
                ),
                if (afterIcon != null)
                  Icon(afterIcon, color: ThemeHelper.icon(context), size: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
