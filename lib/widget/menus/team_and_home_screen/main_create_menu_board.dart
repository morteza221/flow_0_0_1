import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class MainCreateMenuBoard extends StatefulWidget {
  final Function(int) onChanged;
  const MainCreateMenuBoard({super.key, required this.onChanged});

  @override
  State<MainCreateMenuBoard> createState() => _MainCreateMenuBoardState();
}

class _MainCreateMenuBoardState extends State<MainCreateMenuBoard> {
  @override
  Widget build(BuildContext context) {
    return StyleMenu(
      height: 226,
      hpadding: 0.0,
      column: Column(children: [_buildBoard(), _buildSrartTampelete()]),
    );
  }

  Widget _buildBoard() {
    return InkWell(
      onTap: () {
        widget.onChanged(2);
      },
      hoverColor: ThemeHelper.hover(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 7),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                MText(text: "ایجاد تخته", fontSize: 16),
                SizedBox(width: 7),
                Icon(
                  Icons.dashboard_customize_rounded,
                  color: ThemeHelper.icon(context),
                ),
              ],
            ),
            SizedBox(height: 5),
            Directionality(
              textDirection: TextDirection.rtl,
              child: MText(
                text:
                    "یک تخته از کارت‌هایی تشکیل شده که بر اساس لیست مرتب شده‌اند. از آن برای مدیریت پروژه‌ها، پیگیری اطلاعات یا سازماندهی هر چیزی استفاده کنید.",
                fontSize: 12,
                fontWeight: FontWeight.w300,
                textAlign: TextAlign.justify,
                height: 1.7,
              ),
            ),
          ],
        ),
      ),
    );
  }
   Widget _buildSrartTampelete() {
    return InkWell(
      onTap: () {
        widget.onChanged(8);
      },
      hoverColor: ThemeHelper.hover(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 7),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                MText(text: "ایجاد تیم", fontSize: 16),
                SizedBox(width: 7),
                Icon(
                  Icons.group_outlined,
                  color: ThemeHelper.icon(context),
                ),
              ],
            ),
            SizedBox(height: 5),
            Directionality(
              textDirection: TextDirection.rtl,
              child: MText(
                text:
                     "تیم‌ها به شما امکان می‌دهند چندین تخته و اعضا را در یک فضای کاری مشترک سازماندهی کنید. اعضای تیم می‌توانند به تخته‌های مشترک دسترسی داشته و با همکاری یکدیگر پروژه‌ها را پیش ببرند.",
                fontSize: 12,
                fontWeight: FontWeight.w300,
                textAlign: TextAlign.justify,
                height: 1.7,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _buildSrartTampelete() {
  //   return InkWell(
  //     onTap: () {
  //       widget.onChanged(8);
  //     },
  //     hoverColor: ThemeHelper.hover(context),
  //     child: Padding(
  //       padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 7),
  //       child: Column(
  //         children: [
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.end,
  //             children: [
  //               MText(text: "ایجاد تیم", fontSize: 16),
  //               SizedBox(width: 7),
  //               Icon(Icons.group_outlined, color: ThemeHelper.icon(context)),
  //             ],
  //           ),
  //           SizedBox(height: 5),
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.end,
  //             children: [
  //               Directionality(
  //                 textDirection: TextDirection.rtl,
  //                 child: MText(
  //                   overflow: TextOverflow.ellipsis,
  //                   text:"",
  //                   fontSize: 12,
  //                   fontWeight: FontWeight.w300,
  //                   height: 1.7,
  //                   textAlign: TextAlign.justify,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
}
