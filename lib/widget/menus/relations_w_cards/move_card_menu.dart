import 'package:flow/config.dart';
import 'package:flow/model/card.dart';
import 'package:flow/model/list.dart';
import 'package:flow/service/card_service.dart';
import 'package:flow/utils/async_queue.dart';
import 'package:flow/utils/dd.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/widget/common/btn.dart';
import 'package:flow/widget/common/custom_select.dart';
import 'package:flow/widget/menus/common/header_menus.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MoveCardMenu extends StatefulWidget {
  final Map<ListModel, List<CardModel>> lists;
  final CardModel card;
  final Function(int) onChangedMenu;
  const MoveCardMenu({
    super.key,
    required this.lists,
    required this.card,
    required this.onChangedMenu,
  });

  @override
  State<MoveCardMenu> createState() => _MoveCardMenuState();
}

class _MoveCardMenuState extends State<MoveCardMenu> {
  final MainController controller = Get.find<MainController>();
  List<SelectOption> listoptions = [];
  List<SelectOption> positionOptions = [];
  ListModel? selectedList;
  int? selectedPosition;

  ListModel currentList() {
    return selectedList ??
        widget.lists.keys
            .where((l) => l.id == widget.card.itemListId && l.deletedAt == null)
            .first;
  }

  int calculateDefaultPosition() {
    final isSameList = currentList().id == widget.card.itemListId;
    final allCards = widget.lists[currentList()] ?? [];
    final activeCards = allCards
        .where((card) => card.deletedAt == null)
        .toList();

    if (isSameList) {
      final activePosition = activeCards.indexWhere(
        (card) => card.id == widget.card.id,
      );
      return activePosition >= 0 ? activePosition : activeCards.length;
    } else {
      return activeCards.length;
    }
  }

  int currentPosition() {
    return selectedPosition ?? calculateDefaultPosition();
  }

  void updateListOptions() {
    listoptions.clear();
    widget.lists.forEach((key, value) {
      if (key.deletedAt == null) {
        listoptions.add(
          SelectOption(value: key.id.toString(), label: key.title),
        );
      }
    });
  }

  void updatePositionOptions() {
    positionOptions.clear();

    final allCards = widget.lists[currentList()] ?? [];
    final activeCards = allCards
        .where((card) => card.deletedAt == null)
        .toList();
    final isSameList = currentList().id == widget.card.itemListId;

    if (isSameList) {
      for (int i = 0; i < activeCards.length; i++) {
        if (activeCards[i].id == widget.card.id) {
          continue;
        }
        positionOptions.add(
          SelectOption(value: i.toString(), label: (i + 1).toString()),
        );
      }
    } else {
      for (int i = 0; i <= activeCards.length; i++) {
        positionOptions.add(
          SelectOption(value: i.toString(), label: (i + 1).toString()),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    updateListOptions();
    updatePositionOptions();
  }

  @override
  Widget build(BuildContext context) {
    return StyleMenu(
      marginT: 100,
      marginR: 0,
      height: 180,
      column: Column(
        children: [
          _buildHeaderMenu(),
          SizedBox(height: 24),
          _buildSelctorPosition(),
          SizedBox(height: 18),
          _buildMoveBtn(),
        ],
      ),
    );
  }

  Widget _buildHeaderMenu() {
    return HeaderMenus(
      height: 32,
      close: () => widget.onChangedMenu(0),
      title: "انتقال کارت",
    );
  }

  Widget _buildSelctorPosition() {
    return Row(
      children: [
        Flexible(
          flex: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              MText(text: "موقعیت", fontWeight: FontWeight.w400),
              const SizedBox(height: 8),
              CustomSelect(
                height: 36,
                options: positionOptions,
                onChanged: (value) {
                  setState(() {
                    selectedPosition = int.parse(value);
                  });
                },
                value: currentPosition().toString(),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              MText(text: "لیست", fontWeight: FontWeight.w400),
              const SizedBox(height: 8),
              CustomSelect(
                placeholder: currentList().title,
                height: 36,
                options: listoptions,
                onChanged: (value) {
                  setState(() {
                    selectedList = widget.lists.keys
                        .where((e) => e.id == int.parse(value))
                        .first;
                    selectedPosition = null;
                    updatePositionOptions();
                  });
                },
                value: currentList().id.toString(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMoveBtn() {
    return Row(
      children: [
        MBtn(
          text: "انتقال",
          onprossed: () async {
            widget.onChangedMenu(0);
            _handleMove();
          },
          radius: mSradius,
          fontSize: 14,
          fontWeight: FontWeight.w300,
        ),
      ],
    );
  }

  void _handleMove() async {
    // ✅ به‌روزرسانی اپتیمایستیک
    controller.updateCardList(widget.card.id, currentList().id);

    AsyncQueue.addToQueue(
      task: () async {
        await CardService.move(
          cardId: widget.card.id.toString(),
          listId: currentList().id.toString(),
          position: (currentPosition() + 1).toString(),
        );
      },
      onError: (e) {
        // در صورت خطا، بازگرداندن به لیست قبلی
        controller.updateCardList(widget.card.id, widget.card.itemListId);
      },
    );
  }
}
