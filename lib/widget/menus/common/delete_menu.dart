import 'package:flow/config.dart';

import 'package:flow/widget/common/btn.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/menus/common/header_menus.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flutter/material.dart';

class DeleteMenu extends StatelessWidget {
  final Function(int) onChangedMenu;
  final String? desc;
  final String title;
  final String textButton;
  final VoidCallback task;
  final double marginT;
  final Color bgColor;
  final Alignment alignment;

  const DeleteMenu({
    super.key,
    required this.task,
    required this.onChangedMenu,
    this.desc,
    this.textButton = "بستن",
    this.title = "بستن",
    this.marginT = 0,
    this.bgColor = Colors.redAccent,
    this.alignment = Alignment.topCenter,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: alignment,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            FocusScope.of(context).unfocus();
            onChangedMenu(0);
          },
          child: Container(color: Colors.black26),
        ),
        StyleMenu(
          marginT: marginT,
          dynamicHeight: true,
          marginR: 0,
          column: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HeaderMenus(close: () => onChangedMenu(0), title: title),
              if (desc != null)
                MText(
                  textAlign: TextAlign.justify,
                  fontWeight: FontWeight.w300,
                  text: desc!,
                ),
              SizedBox(height: 12),
              MBtn(
                text: textButton,
                fontSize: 14,
                radius: mSradius,
                backgroundColor: bgColor,
                onprossed: task,
              ),SizedBox(height: 8,)
            ],
          ),
        ),
      ],
    );
  }
}
