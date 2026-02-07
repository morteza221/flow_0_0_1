import 'package:flow/config.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/menus/common/header_menus.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flow/widget/menus/team_and_home_screen/tampelete_top.dart';
import 'package:flow/widget/common/btn.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class MainTampeleteMenuBoard extends StatefulWidget {
  final Function(int) onChanged;
  const MainTampeleteMenuBoard({super.key, required this.onChanged});

  @override
  State<MainTampeleteMenuBoard> createState() => _MainTampeleteMenuBoardState();
}

class _MainTampeleteMenuBoardState extends State<MainTampeleteMenuBoard> {
  bool _isExpanded = true;
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.center,
      children: [
        StyleMenu(
          height: _isExpanded == true ? 627 : 177,
          hpadding: 0,
          wpadding: 0,
          column: Column(
            children: [_buildHeader(), _buildTopTemplete(), _buildFotter()],
          ),
        ),
      ],
    );
  }

  _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: mLpadding),
      child: HeaderMenus(
        close: () {widget.onChanged(0);},
        title: "از قالب ایجاد کنید",
        iconback: true,
        back: () {widget.onChanged(1);},
      ),
    );
  }

  _buildTopTemplete() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: mLpadding),
      child: TemplatesSection(
        onChanged: (p0) => setState(() => _isExpanded = p0),
      ),
    );
  }

  _buildFotter() {
    buildText() {
      return SizedBox(
        height: 20,
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Directionality(
                textDirection: TextDirection.rtl,
                child: MText(
                  text: "صدها قالب از جامعه Flow را ببینید",
                  textAlign: TextAlign.justify,
                ),
              ),
              SizedBox(width: 12),
              Icon(
                Icons.dashboard_rounded,
                color: ThemeHelper.mainBrand(context),
                size: 24,
              ),
            ],
          ),
        ),
      );
    }

    // create btn with tamplete
    Widget buildExploreTampleteBtn() {
      return SizedBox(
        height: 32,
        width: double.infinity,
        child: MBtn(
          text: "الگوها را کاوش کنید",
          onprossed: () {
            // در برنامه Flutter این مقادیر رو چاپ کنید
          },
          radius: mSradius,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          backgroundColor: ThemeHelper.secondBackground(context),
          color: ThemeHelper.mainText(context),
        ),
      );
    }

    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: ThemeHelper.mainBackground(context),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(mMradius),
          bottomRight: Radius.circular(mMradius),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: mLpadding),
        child: Column(
          children: [
            SizedBox(height: 16),

            buildText(),
            SizedBox(height: 12),
            buildExploreTampleteBtn(),
          ],
        ),
      ),
    );
  }
}
