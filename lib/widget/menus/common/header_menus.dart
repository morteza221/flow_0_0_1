import 'package:flow/widget/common/icon.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class HeaderMenus extends StatelessWidget {
  final Function() close;
  final Function()? back;
  final bool iconback;
  final String title;
  final double height;

  const HeaderMenus({
    super.key,
    required this.close,
    this.back,
    this.iconback = false,
    required this.title, this.height=48,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          MIcon(icon: Icons.close, ontap: close),
          if (iconback)
            Center(
              child: MText(
                text: title,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          if (!iconback)
            Expanded(
              child: Center(
                child: MText(
                  text: title,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

          if (iconback)
            MIcon(icon: Icons.arrow_forward_ios_rounded, ontap: back,sizeIcon: 16,),
        ],
      ),
    );
  }
}
