import 'package:flow/widget/common/icon.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class HeaderMenus extends StatelessWidget {
  final Function() close;
  final Function()? back;
  final bool iconback;
  final String title;

  const HeaderMenus({
    super.key,
    required this.close,
    this.back,
    this.iconback = false,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          MIcon(icon: Icons.close, ontap: close),
          if (iconback) Center(child: MText(text: title, fontSize: 14,fontWeight: FontWeight.w500,)),
         if (!iconback) Expanded(child: Center(child: MText(text: title, fontSize: 14,fontWeight: FontWeight.w500,))),

          if (iconback)
            MIcon(icon: Icons.arrow_forward_ios_rounded, ontap: back),
        ],
      ),
    );
  }
}
