import 'package:flow/config.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flow/widget/common/switch.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class NotificationMenu extends StatefulWidget {
    final double screenWidth;

  const NotificationMenu({super.key, required this.screenWidth});

  @override
  State<NotificationMenu> createState() => _NotificationMenuState();
}


class _NotificationMenuState extends State<NotificationMenu> {
  bool defualtValue = false;
  // bool defualtValue = _showActivity.get("bool", defaultValue: false);
  @override
  Widget build(BuildContext context) {
    double marginL = widget.screenWidth > 320 ? 10 : 0;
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
      height: 570,
      width: width(),
      column: Column(
        children: [
          header(),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            width: 360,
            height: 2,
            color: ThemeHelper.border(context),
          ),
          body(),
          message("تیم جدید",1),
        ],
      ),
    );
  }

  Widget header() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        MSwitch(
          text: "نمایش همه ی پیام ها",
          defualtValue: defualtValue,
          onChanged: (value) {
            // _showActivity.put("bool", value);
            setState(() => defualtValue = value);
          },
        ),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: mLpadding),
          child: MText(
            text: 'اعلان ها',
            fontSize: 18,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget body() {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, color: ThemeHelper.icon(context)),
          SizedBox(height: 12),
          MText(text: "جعبه پیام ها خالیست"),
        ],
      ),
    );
  }

  Widget message(teamname,status) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 240,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(mSradius),
              border: Border.all(color: ThemeHelper.border(context)),
            ),
            child: Column(
              children: [
                Container(
                  height: 36,
                  width: double.infinity,
                  color: ThemeHelper.border(context),
                  child:  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        MText(text: teamname),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 18),
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(width: 1, color: ThemeHelper.border(context)),
            // color: ThemeHelper.mainBrand(context)
          ),
          height: 20,
          width: 20,
          child:status==0? Container(
            margin: EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: ThemeHelper.mainBrand(context),
              shape: BoxShape.circle,
            ),
          ):null
        ),
      ],
    );
  }
}
