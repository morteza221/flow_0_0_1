import 'package:flow/service/board_service.dart';
import 'package:flow/theme/dark_color.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/async_queue.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/utils/width_a_height_context.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/menus/common/header_menus.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BoardVisibilityMenu extends StatefulWidget {
  final String visibility;
  final int boardId;
  final bool inMenu;
  final Function(int) onChangedMenu;
  const BoardVisibilityMenu({
    super.key,
    required this.visibility,
    required this.onChangedMenu,
    required this.boardId,  
    this.inMenu = false,
  });

  @override
  State<BoardVisibilityMenu> createState() => _BoardVisibilityMenuState();
}

class _BoardVisibilityMenuState extends State<BoardVisibilityMenu> {
  String? v;
  final MainController controller = Get.find<MainController>();
  
  String currentVisibility() {
    return controller.getBoardById(widget.boardId)?.visibility ?? widget.visibility;
  }

  void ontap(String visibility) async {
    // به‌روزرسانی اپتیمایستیک
    final board = controller.getBoardById(widget.boardId);
    if (board != null) {
      final updatedBoard = board.copyWith(visibility: visibility);
      controller.hive.saveBoard(updatedBoard);
    }
    
    setState(() {
      v = visibility;
    });
    
    AsyncQueue.addToQueue(
      task: () async {
        await BoardService.edit(
          boardId: widget.boardId.toString(),
          visibility: visibility,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = widthContext(context);
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        widget.onChangedMenu(0);
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        color: Colors.black26,
        child: StyleMenu(
          mainAxisAlignment: MainAxisAlignment.start,
          height: 282,
          width: screenWidth > 324 ? 334 : null,
          marginT: widget.inMenu ? 232 : 103,
          hpadding: 0,
          column: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              buildHeader(),
              _buildPrivate(),
              _buildTeam(),
              _buildPublic(),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: HeaderMenus(
        close: () => widget.onChangedMenu(0),
        title: "قابلیت مشاهده تخته",
      ),
    );
  }

  Widget _buildPrivate() {
    return InkWell(
      hoverColor: ThemeHelper.hover(context),
      onTap: () {
        ontap("private");
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (currentVisibility() == "private")
                  Icon(Icons.check, color: ThemeHelper.icon(context), size: 16),
                SizedBox(width: 12),
                MText(text: "خصوصی", fontWeight: FontWeight.w500),
                SizedBox(width: 12),
                Icon(Icons.lock_outline_rounded, color: Colors.red, size: 16),
              ],
            ),
            SizedBox(height: 5),
            MText(
              fontWeight: FontWeight.w300,
              height: 1.6,
              fontSize: 12,
              textAlign: TextAlign.justify,
              text: "فقط اعضای تخته می‌توانند این تخته را ببینند . مدیر و مالک گروه میتوانند اعضاء یا تخته را حذف کنند.",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeam() {
    return InkWell(
      hoverColor: ThemeHelper.hover(context),
      onTap: () {
        ontap("team");
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (currentVisibility() == "team")
                  Icon(Icons.check, color: ThemeHelper.icon(context), size: 16),
                SizedBox(width: 12),
                MText(text: "تیم", fontWeight: FontWeight.w500),
                SizedBox(width: 12),
                Icon(Icons.group_outlined, color: darkColors.icon, size: 16),
              ],
            ),
            SizedBox(height: 5),
            MText(
              fontWeight: FontWeight.w300,
              height: 1.6,
              fontSize: 12,
              textAlign: TextAlign.justify,
              text: "همه ی اعضای تیم  می‌توانند برد را مشاهده و ویرایش کنند.",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPublic() {
    return InkWell(
      hoverColor: ThemeHelper.hover(context),
      onTap: () {
        ontap("public");
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (currentVisibility() == "public")
                  Icon(Icons.check, color: ThemeHelper.icon(context), size: 16),
                SizedBox(width: 12),
                MText(text: "عمومی", fontWeight: FontWeight.w500),
                SizedBox(width: 12),
                Icon(Icons.public_rounded, color: Colors.green[600], size: 16),
              ],
            ),
            SizedBox(height: 5),
            MText(
              fontWeight: FontWeight.w300,
              height: 1.6,
              fontSize: 12,
              textAlign: TextAlign.justify,
              text: "همه افراد در اینترنت می‌توانند تخته را ببینند اما فقط اعضای تیم می توانند برد رو ویرایش کنند",
            ),
          ],
        ),
      ),
    );
  }
}