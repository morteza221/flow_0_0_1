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
            .where(
              (l) => l.id == widget.card.itemListId && l.deletedAt == null,
            ) // اضافه شده
            .first;
  }

  // محاسبه موقعیت پیش‌فرض
int calculateDefaultPosition() {
  final isSameList = currentList().id == widget.card.itemListId;
  final allCards = widget.lists[currentList()] ?? [];
  final activeCards = allCards.where((card) => card.deletedAt == null).toList();

  if (isSameList) {
    // موقعیت کارت در میان کارت‌های فعال
    final activePosition = activeCards.indexWhere((card) => card.id == widget.card.id);
    return activePosition >= 0 ? activePosition : activeCards.length;
  } else {
    // اگر به لیست دیگری می‌رود، آخرین موقعیت در بین کارت‌های فعال
    return activeCards.length;
  }
}

  int currentPosition() {
    return selectedPosition ?? calculateDefaultPosition();
  }

  void updateListOptions() {
    listoptions.clear();
    widget.lists.forEach((key, value) {
      // فیلتر: فقط لیست‌هایی که آرشیو نشده‌اند
      if (key.deletedAt == null) {
        listoptions.add(SelectOption(value: key.id.toString(), label: key.title));
      }
    });
  }

  void updatePositionOptions() {
    positionOptions.clear();

    // ۱. دریافت کارت‌های لیست جاری و فیلتر کردن کارت‌های آرشیو شده
    final allCards = widget.lists[currentList()] ?? [];
    final activeCards = allCards
        .where((card) => card.deletedAt == null)
        .toList();

    final isSameList = currentList().id == widget.card.itemListId;

    // ۲. اگر در لیست خودش هستیم
    if (isSameList) {
      // فقط بر اساس کارت‌های فعال حلقه بزنیم
      for (int i = 0; i < activeCards.length; i++) {
        // موقعیت کارت فعلی در میان کارت‌های فعال را پیدا کن
        if (activeCards[i].id == widget.card.id) {
          // موقعیت کارت جاری را در لیست فعال‌ها نشان نده (چون در حال انتقال است)
          continue;
        }
        positionOptions.add(
          SelectOption(value: i.toString(), label: (i + 1).toString()),
        );
      }
    } else {
      // ۳. اگر به لیست دیگری منتقل می‌شود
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

  /// هدر منوی انتقال کارت
  Widget _buildHeaderMenu() {
    return HeaderMenus(
      height: 32,
      close: () => widget.onChangedMenu(0),
      title: "انتقال کارت",
    );
  }

  /// بخش انتخاب موقعیت جدید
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
                        .where((e) => e.id == value)
                        .first;
                    // ریست کردن موقعیت انتخاب شده
                    selectedPosition = null;
                    // به‌روزرسانی موقعیت‌ها برای لیست جدید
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

  ///دکمه انتقال
  Widget _buildMoveBtn() {
    return Row(
      children: [
        MBtn(
          text: "انتقال",
          onprossed: () async {
            widget.onChangedMenu(0);
            dd("${currentList().id} + ${currentPosition().toString()}");
            dd(widget.card.id);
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
    AsyncQueue.addToQueue(
      task: () async {
        await CardService.move(
          widget.card.id.toString(),
          currentList().id.toString(),
          (currentPosition() + 1).toString(),
        );
      },
      onSuccess: () {
        controller.optimisticUpdateCard(
          widget.card.copyWith(
            itemListId: currentList().id,
            position: currentPosition(),
          ),
        );
      },
    );
  }
}
