import 'package:flow/service/auth.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flow/widget/common/text_button.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class MoreMenu extends StatelessWidget {
  final Function(int) accountMenu;
  const MoreMenu({super.key, required this.accountMenu});

  @override
  Widget build(BuildContext context) {
    return StyleMenu(
      height: 180,
      hpadding: 0,
      mainAxisAlignment: MainAxisAlignment.start,
      column: Column(
        children: [
          Center(
            child: SizedBox(
              height: 40,
              child: MTextBtn(
                onprossed: (){accountMenu(5);},
                text: "حساب کاربری",
                beforeWidget: Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.green,
                    ),
                    height: 24,
                    width: 24,
                    child: Center(
                      child: MText(text: "م", color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 32,
            child: MTextBtn(
              onprossed: () {},
              text: "بازخورد",
              beforeIcon: Icons.feedback_rounded,
            ),
          ),
          SizedBox(
            height: 32,
            child: MTextBtn(
              onprossed: () {},
              text: "هشدار ها",
              beforeIcon: Icons.notifications_none,
            ),
          ),
          SizedBox(
            height: 32,
            child: MTextBtn(
              onprossed: () {},
              text: "اطلاعات",
              beforeIcon: Icons.help_outline_outlined,
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 5),
            width: 280,
            height: 1,
            color: ThemeHelper.border(context),
          ),
          SizedBox(
            height: 32,
            child: MTextBtn(
              onprossed: () async {
                await Auth.logout();
              },
              text: "خروج از حساب",
            ),
          ),
        ],
      ),
    );
  }
}
