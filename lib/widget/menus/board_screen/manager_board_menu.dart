import 'package:flow/model/board.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/widget/menus/board_screen/activities_menu.dart';
import 'package:flow/widget/menus/board_screen/archived_menu.dart';
import 'package:flow/widget/menus/board_screen/board_members.dart';
import 'package:flow/widget/menus/board_screen/board_options_menu.dart';
import 'package:flow/widget/menus/board_screen/board_visibility.dart';
import 'package:flow/widget/menus/relations_w_cards/card_menu.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ManagerBoardMenu extends StatefulWidget {
  final int showMenu;
  final int boardId;
  final Function(int) onMenuChanged;

  const ManagerBoardMenu({
    super.key,
    required this.showMenu,
    required this.onMenuChanged,
    required this.boardId,
  });

  @override
  State<ManagerBoardMenu> createState() => _ManagerBoardMenuState();
}

class _ManagerBoardMenuState extends State<ManagerBoardMenu> {
  final MainController controller = Get.find<MainController>();
  String currentVisibility() {
    BoardModel? board = controller.getBoardById(widget.boardId);
    return board!.visibility;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
            widget.onMenuChanged(0);
          },
          behavior: HitTestBehavior.opaque,
          child: Container(color: Colors.black26, ),
        ),
        child()
      ],
    );
  }

  Widget child() {
    switch (widget.showMenu) {
      case 1:
        return BoardVisibilityMenu(
          boardId: widget.boardId,
          visibility: currentVisibility(),
          onChangedMenu: (p0) => widget.onMenuChanged(p0),
        );
      case 2:
        return ActivitiesMenu(
          boardId: widget.boardId,
          onMenuChanged: widget.onMenuChanged,
        );
      case 3:
        return ArchivesMenu(
          boardId: widget.boardId,
          onMenuChanged: (p0) => widget.onMenuChanged(p0),
        );
      case 4:
        return BoardOptionsMenu(
          onChangedMenu: (p0) => widget.onMenuChanged(p0),
          boardId: widget.boardId,
        );
        case 5 :
        return BoardMembersMenu(onChangedMenu: (p0) => widget.onMenuChanged(p0), boardId: widget.boardId);
      default:
        return const Placeholder();
    }
  }
}
