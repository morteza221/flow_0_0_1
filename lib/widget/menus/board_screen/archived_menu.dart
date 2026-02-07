import 'package:flow/config.dart';
import 'package:flow/model/card.dart';
import 'package:flow/model/list.dart';
import 'package:flow/service/card_service.dart';
import 'package:flow/service/list_service.dart';
import 'package:flow/theme/dark_color.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/async_queue.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/utils/width_a_height_context.dart';
import 'package:flow/widget/common/btn.dart';
import 'package:flow/widget/menus/common/delete_menu.dart';
import 'package:flow/widget/menus/common/header_menus.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flow/widget/common/scrollbar_side.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ArchivesMenu extends StatefulWidget {
  final int boardId;
  final Function(int) onMenuChanged;
  const ArchivesMenu({
    super.key,
    required this.boardId,
    required this.onMenuChanged,
  });

  @override
  State<ArchivesMenu> createState() => _ArchivesMenuState();
}

class _ArchivesMenuState extends State<ArchivesMenu> {
  final MainController controller = Get.find<MainController>();
  bool cardArchive = false;
  int? showDeleteMenu;
  int? cardDeleteId;

  List<ListModel> listAchived() {
    return controller.getArchivedListsByBoard(widget.boardId);
  }

  @override
  Widget build(BuildContext context) {
    List<CardModel> cardArchived = controller.getArchivedCardsByBoard(
      widget.boardId,
    );

    return Stack(
      children: [
        StyleMenu(
          dynamicHeight: true,
          hpadding: 0,
          marginT: 103,
          height: null,
          mainAxisAlignment: MainAxisAlignment.start,
          column: IntrinsicHeight(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: HeaderMenus(
                    close: () => widget.onMenuChanged(0),
                    title: "بایگانی",
                  ),
                ),
                const SizedBox(height: 8),
                buildBtn(),
                SizedBox(height: 12),
                if (!cardArchive)
                  buildBodyListArchive(archivedList: listAchived()),
                if (cardArchive)
                  buildBodyCardArchive(archivedList: cardArchived),
              ],
            ),
          ),
        ),

        // Positioned.fill(child: Container(color: Colors.black12,child: Center(child: DeleteMenu(task:()=>deleteCard , onChangedMenu:(p0){widget.onMenuChanged(p0);}),),))
      ],
    );
  }

  Widget buildBtn() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        buildBtnSelectList(
          text: "کارت ها",
          changeList: true,
          btn: !cardArchive,
        ),
        SizedBox(width: 8),
        buildBtnSelectList(
          text: "لیست ها",
          changeList: false,
          btn: cardArchive,
        ),
      ],
    );
  }

  Widget buildBtnSelectList({
    required String text,
    required bool changeList,
    required bool btn,
  }) {
    if (!btn) {
      return Opacity(
        opacity: 0.5,
        child: Container(
          width: 135,
          height: 32,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(mSradius),
            color: ThemeHelper.secondBackground(context),
          ),
          child: Center(child: MText(text: text, fontSize: 15)),
        ),
      );
    }
    return SizedBox(
      width: 135,
      child: MBtn(
        fontSize: 15,
        onprossed: () => setState(() {
          cardArchive = changeList;
        }),
        text: text,
        backgroundColor: Colors.blue.withAlpha(200),
        radius: mSradius,
      ),
    );
  }

  Widget buildBodyListArchive({required List<ListModel> archivedList}) {
    Widget buildListArchived({required List<ListModel> archivedList}) {
      return Padding(
        padding: const EdgeInsets.only(right: 16.0, left: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: archivedList.map((a) {
            return _ArchiveItem(
              title: a.title,
              onRestore: () => restoreList(a),
              onDelete: () => deleteList(a.id),
            );
          }).toList(),
        ),
      );
    }

    if (archivedList.isEmpty) {
      return SizedBox(
        height: 100,
        child: Center(child: MText(text: "لیستی وجود نداره!")),
      );
    }

    if (archivedList.isNotEmpty && archivedList.length > 6) {
      return SizedBox(
        height: heightContext(context) - 223,
        child: MScrollBar(
          verticalThickness: 8,
          alwaysVisible: true,
          child: buildListArchived(archivedList: archivedList),
        ),
      );
    }
    return buildListArchived(archivedList: archivedList);
  }

  Widget buildBodyCardArchive({required List<CardModel> archivedList}) {
    Widget buildCardArchived({required List<CardModel> archivedList}) {
      return Padding(
        padding: const EdgeInsets.only(right: 16.0, left: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: archivedList.map((a) {
            return _ArchiveItem(
              title: a.title,
              onRestore: () => restoreCard(a, archivedList),
              onDelete: () => deleteCard(a.id),
            );
          }).toList(),
        ),
      );
    }

    if (archivedList.isEmpty) {
      return SizedBox(
        height: 100,
        child: Center(child: MText(text: "کارتی وجود نداره!")),
      );
    }

    if (archivedList.isNotEmpty && archivedList.length > 6) {
      return SizedBox(
        height: 554,
        child: MScrollBar(
          verticalThickness: 8,
          alwaysVisible: true,
          child: buildCardArchived(archivedList: archivedList),
        ),
      );
    }
    return buildCardArchived(archivedList: archivedList);
  }

  void restoreList(ListModel list) {
    // Optimistic update
    final restoredList = list.copyWith(deletedAt: null);
    controller.addOrUpdateList(restoredList);
    controller.repo.listsByBoard.refresh();
    // ارسال به سرور
    AsyncQueue.addToQueue(
      task: () async => await ListService.restore(list.id.toString()),
    );
  }

  void restoreCard(CardModel card, List<CardModel> archive) {
    // TODO: پیاده‌سازی بازیابی کارت
    print('بازیابی کارت: ${card.title}');
    archive.remove(card);
    AsyncQueue.addToQueue(
      task: () async {
        await CardService.restore(card.id);
      },
    );
  }

  void deleteList(int listId) {
    AsyncQueue.addToQueue(
      task: () async {
        await ListService.delete(listId.toString());
      },
    );
    // print('حذف دائمی لیست: $listId');
  }

  void deleteCard(int cardId) {
    // TODO: پیاده‌سازی حذف دائمی کارت
    print('حذف دائمی کارت: $cardId');
    AsyncQueue.addToQueue(
      task: () async {
        await CardService.delete(cardId);
      },
    );
  }
}

class _ArchiveItem extends StatelessWidget {
  final String title;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  const _ArchiveItem({
    required this.title,
    required this.onRestore,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: ThemeHelper.secondBackground(context).withAlpha(120),
        borderRadius: BorderRadius.circular(mSradius),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // دکمه‌های عملیات
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(mSradius),
                onTap: onDelete,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.red.withAlpha(50),
                    borderRadius: BorderRadius.circular(mSradius),
                  ),
                  height: 32,
                  width: 32,
                  child: Icon(
                    Icons.delete_forever,
                    size: 20,
                    color: darkColors.icon,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              MBtn(
                leading: Icon(
                  Icons.settings_backup_restore_rounded,
                  size: 18,
                  color: ThemeHelper.icon(context),
                ),
                fontSize: 12,
                onprossed: onRestore,
                text: "بازیابی",
                hpadding: 12,
                radius: mSradius,
                backgroundColor: ThemeHelper.secondBackground(context),
              ),
            ],
          ),

          // عنوان آیتم
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: MText(
                text: title,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
