import 'package:flow/config.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flutter/material.dart';

class GuideMenu extends StatefulWidget {
  final double screenWidth;
  const GuideMenu({super.key, required this.screenWidth});

  @override
  State<GuideMenu> createState() => _GuideMenuState();
}


class _GuideMenuState extends State<GuideMenu> {
  @override
  Widget build(BuildContext context) {
    double marginL =widget. screenWidth > 320 ? 10 : 0;
    double width() {
      if (widget.screenWidth > 450) {
        return 400;
      }
      return 304;
    }

    return StyleMenu(
      mainAxisAlignment: MainAxisAlignment.start,
      marginR: 0,
      marginL: marginL,
      height: 272,
      width: width(),
      column: Column(
        children: [
          header(),
        ],
      ),
    );
  }

  Widget header() {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(mMradius),
          child: Image.asset("images/solo.jpg"),
        ),
        SizedBox(height: 12),
        InkWell(
          borderRadius: BorderRadius.circular(mSradius),
          onTap: () {},
          child: SizedBox(
            height: 32,
            width: 300,
            child: Center(
              child: MText(
                text: ".تازه با فلو آشنا شده‌اید؟  راهنما را بررسی کنید",
                color: ThemeHelper.mainBrand(context),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
