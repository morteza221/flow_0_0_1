import 'package:flow/model/card.dart';
import 'package:flow/model/list.dart';
import 'package:flow/service/card_service.dart';
import 'package:flow/service/message_service.dart';
import 'package:flow/utils/async_queue.dart';
import 'package:flow/utils/dd.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/widget/menus/relations_w_cards/card_members_menu.dart';
import 'package:flow/widget/menus/common/delete_menu.dart';
import 'package:flow/widget/menus/relations_w_cards/edit_date_menu.dart';
import 'package:flow/widget/menus/relations_w_cards/edit_desc_card_menu.dart';
import 'package:flow/widget/menus/relations_w_cards/move_card_menu.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ManagerCardMenu extends StatelessWidget {
  final int showMenu;
  final Function(int) onChangedMenu;
  final Map<ListModel, List<CardModel>> lists;
  final CardModel card;
  final int boardId;
  final double? marginT;
  final int? messageId;
  const ManagerCardMenu({
    super.key,
    this.marginT,
    required this.onChangedMenu,
    required this.showMenu,
    required this.lists,
    required this.card,
    required this.boardId,
    this.messageId,
  });

  @override
  Widget build(BuildContext context) {
    final MainController controller = Get.find<MainController>();
    return Stack(
      alignment: Alignment.topCenter,

      children: [
        GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
            onChangedMenu(0);
          },
          behavior: HitTestBehavior.opaque,
          child: Container(color: Colors.black12),
        ),
        handleShowMenu(controller),
      ],
    );
  }

  Widget handleShowMenu(MainController controller) {
    switch (showMenu) {
      case 1:
        return MoveCardMenu(
          lists: lists,
          card: card,
          onChangedMenu: (v) => onChangedMenu(v),
        );
      case 2:
        return EditDescCardMenu(
          onChangedMenu: (p0) => onChangedMenu(p0),
          card: card,
        );
      case 3:
        return CardMembersMenu(
          onChangedMenu: (p0) => onChangedMenu(p0),
          card: card,
          boardId: boardId,
        );
      case 4:
        return EditDateMenu(
          onChangedMenu: (p0) => onChangedMenu(p0),
          card: card,
        );
      case 5:
        return _buildArchiveMenu();
      case 6:
        return _buildDeleteMessage();
      default:
        return SizedBox.shrink();
    }
  }

  Widget _buildArchiveMenu() {
    return DeleteMenu(
      task: () {
        onChangedMenu(0);

        AsyncQueue.addToQueue(
          task: () async {
            await CardService.archive(card.id);
          },
        );
      },
      onChangedMenu: (p0) => onChangedMenu(p0),
      title: "آرشیو",
      textButton: "تایید",
      alignment: Alignment.center,
      desc:
          "کارت های آرشیو شده را می توانید در لیست ایتم های آرشیو شده تخته بیابید.",
    );
  }

  Widget _buildDeleteMessage() {
    return DeleteMenu(
      alignment: Alignment.center,
      task: () {
        onChangedMenu(0);
        if (messageId != null) {
          dd(messageId);
          AsyncQueue.addToQueue(
            task: () async {
              await MessageService.delete(messageId!);
            },
          );
        }
      },
      onChangedMenu: (p0) => onChangedMenu(p0),
      title: "حذف",
      textButton: "تایید",
      marginT: 0,
      desc: "این پیام دیگر در دسترس نخواهد بود.",
    );
  }
}
