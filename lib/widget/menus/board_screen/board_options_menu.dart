import 'package:flow/config.dart';
import 'package:flow/model/board.dart';
import 'package:flow/service/board_service.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/async_queue.dart';
import 'package:flow/utils/background_decoration.dart';
import 'package:flow/utils/check_access.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/utils/width_a_height_context.dart';
import 'package:flow/widget/menus/common/header_menus.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flow/widget/menus/board_screen/colors_menu.dart';
import 'package:flow/widget/menus/board_screen/board_visibility.dart';
import 'package:flow/widget/menus/common/delete_menu.dart';
import 'package:flow/widget/common/scrollbar_side.dart';
import 'package:flow/widget/common/text_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BoardOptionsMenu extends StatefulWidget {
  final Function(int) onChangedMenu;
  final int boardId;
  const BoardOptionsMenu({
    super.key,
    required this.onChangedMenu,
    required this.boardId,
  });

  @override
  State<BoardOptionsMenu> createState() => _BoardOptionsMenuState();
}

class _BoardOptionsMenuState extends State<BoardOptionsMenu> {
  int showMenu = 0;
  final MainController controller = Get.find<MainController>();
  
  BoardModel? board() {
    return controller.getBoardById(widget.boardId);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        StyleMenu(
          mainAxisAlignment: MainAxisAlignment.start,
          hpadding: 0.0,
          marginT: 103,
          dynamicHeight: true,
          column: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [_buildHeader(), _buildMainBody()],
          ),
        ),
        if (showMenu == 1) buildVisibilityMenu(board()!),
        if (showMenu == 2) _buildColorsMenu(board()!),
        if (showMenu == 3) _buildDeleteMenu(board()!),
        if (showMenu == 4) _buildExitFromBoardMenu(board()!),
      ],
    );
  }

  Widget _buildLine() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      width: double.infinity,
      height: 1,
      color: ThemeHelper.border(context),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: HeaderMenus(
        close: () {
          widget.onChangedMenu(0);
        },
        title: "تنظیمات برد",
      ),
    );
  }

  Widget _buildMainBody() {
    Widget column() {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildShare(),
          if (CheckAccess.editBoard(widget.boardId)) ...[
            _buildVisibility(),
            _buildLine(),
          ],
          _buildStar(board()!),
          if (CheckAccess.editBoard(widget.boardId)) ...[
            _buildBackground(board()!),
            _buildLine(),
          ],
          _buildActivity(),
          _buildArchive(),
          _buildLine(),
          (CheckAccess.editBoard(widget.boardId))
              ? _buildCloseBoard(board()!)
              : _buildExitFromBoard(board()!),
        ],
      );
    }

    return heightContext(context) > 460
        ? column()
        : MScrollBar(
            alwaysVisible: true,
            verticalThickness: 8,
            child: column(),
          );
  }

  Widget _buildShare() {
    return MTextBtn(
      onprossed: () => widget.onChangedMenu(5),
      text: CheckAccess.editBoard(widget.boardId)
          ? "اشتراک گذاری"
          : "اعضای تخته",
      afterWidget: Padding(
        padding: const EdgeInsets.only(left: 8.0),
        child: Icon(
          CheckAccess.editBoard(widget.boardId)
              ? Icons.person_add_alt_1_outlined
              : Icons.group_outlined,
          size: 18,
          color: ThemeHelper.icon(context),
        ),
      ),
    );
  }

  Widget _buildStar(BoardModel board) {
    bool star = board.isStarred as bool;

    return MTextBtn(
      onprossed: () {
        // به‌روزرسانی اپتیمایستیک
        final updatedBoard = board.copyWith(isStarred: !star);
        controller.hive.saveBoard(updatedBoard);
        
        AsyncQueue.addToQueue(
          task: () async {
            await BoardService.toggleStarred(board.id);
          },
        );
        setState(() {});
      },
      text: "ستاره",
      afterWidget: Padding(
        padding: const EdgeInsets.only(left: 8.0),
        child: Icon(
          star ? Icons.star_rate_rounded : Icons.star_border_rounded,
          color: ThemeHelper.icon(context),
          size: 20,
        ),
      ),
    );
  }

  Widget _buildBackground(BoardModel board) {
    return MTextBtn(
      onprossed: () => setState(() {
        showMenu = 2;
      }),
      text: "پس زمینه",
      afterWidget: Container(
        width: 36,
        height: 28,
        decoration: imageDecoration(
          type: board.background.type,
          value: board.background.value,
          radius: mSradius,
        ),
      ),
    );
  }

  Widget _buildVisibility() {
    return MTextBtn(
      onprossed: () => setState(() {
        showMenu = 1;
      }),
      text: "قابلیت مشاهده",
    );
  }

  Widget buildVisibilityMenu(BoardModel? board) {
    return Positioned.fill(
      child: BoardVisibilityMenu(
        visibility: board!.visibility,
        onChangedMenu: (p0) => setState(() {
          showMenu = p0;
        }),
        boardId: board.id,
        inMenu: true,
      ),
    );
  }

  Widget _buildActivity() {
    return MTextBtn(
      onprossed: () {
        widget.onChangedMenu(2);
      },
      text: "فعالیت ها",
    );
  }

  Widget _buildArchive() {
    return MTextBtn(
      onprossed: () {
        widget.onChangedMenu(3);
      },
      text: "بایگانی",
    );
  }

  Widget _buildCloseBoard(BoardModel board) {
    return MTextBtn(
      onprossed: () async {
        setState(() {
          showMenu = 3;
        });
      },
      text: "بستن برد",
    );
  }

  Widget _buildExitFromBoard(BoardModel board) {
    return MTextBtn(
      onprossed: () async {
        setState(() {
          showMenu = 3;
        });
      },
      text: "خروج از برد",
    );
  }

  Widget _buildColorsMenu(BoardModel board) {
    return ColorsMenu(
      onBackgroundSelected: (p0) {
        // به‌روزرسانی اپتیمایستیک
        final updatedBoard = board.copyWith(background: p0);
        controller.hive.saveBoard(updatedBoard);
        
        AsyncQueue.addToQueue(
          task: () async {
            await BoardService.edit(
              boardId: board.id.toString(), 
              background: p0.id.toString()
            );
          },
        );
        setState(() => showMenu = 0);
      },
      onClose: () => setState(() => showMenu = 0),
      selectedBackgroundId: board.background.id,
      margin: 12,
    );
  }

  Widget _buildDeleteMenu(BoardModel board) {
    return DeleteMenu(
      desc: "می‌توانید تخته های بسته شده را در پایین صفحه خانه خود پیدا کرده و دوباره باز کنید.",
      title: "بستن تخته ؟",
      marginT: heightContext(context) > 420
          ? 280
          : heightContext(context) - 145,
      onChangedMenu: (p0) => setState(() => showMenu = 0),
      task: () {
        // به‌روزرسانی اپتیمایستیک
        final archivedBoard = board.copyWith(deletedAt: DateTime.now());
        controller.hive.saveBoard(archivedBoard);
        
        AsyncQueue.addToQueue(
          task: () async {
            await BoardService.archive(board.id, context);
          },
        );
        widget.onChangedMenu(0);
      },
    );
  }

  Widget _buildExitFromBoardMenu(BoardModel board) {
    return DeleteMenu(
      desc: "برد ${board.title} از دسترس شما خارج خواهد شد.",
      title: "خروج از تخته ؟",
      textButton: "خروج",
      marginT: heightContext(context) > 420
          ? 280
          : heightContext(context) - 145,
      onChangedMenu: (p0) => setState(() => showMenu = 0),
      task: () {
        // به‌روزرسانی اپتیمایستیک
        final archivedBoard = board.copyWith(deletedAt: DateTime.now());
        controller.hive.saveBoard(archivedBoard);
        
        AsyncQueue.addToQueue(
          task: () async {
            await BoardService.archive(board.id, context);
          },
        );
        widget.onChangedMenu(0);
      },
    );
  }
}