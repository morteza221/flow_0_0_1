// والد: EditDateMenu

import 'package:flow/config.dart';
import 'package:flow/model/card.dart';
import 'package:flow/service/card_service.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/async_queue.dart';
import 'package:flow/utils/dd.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/widget/common/btn.dart';
import 'package:flow/widget/common/calender_jalili.dart';
import 'package:flow/widget/menus/common/header_menus.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EditDateMenu extends StatefulWidget {
  final Function(int) onChangedMenu;
  final CardModel card;
  const EditDateMenu({
    super.key,
    required this.onChangedMenu,
    required this.card,
  });

  @override
  State<EditDateMenu> createState() => _EditDateMenuState();
}

class _EditDateMenuState extends State<EditDateMenu> {
  final MainController controller = Get.find<MainController>();
  bool enableStartDate = false;
  bool enableEndDate = false;
  DateTime? startDate;
  DateTime? dueDate;

  CardModel card() {
    return controller.getCardById(widget.card.id) ??
        widget.card; // یا از کنترلر بگیری
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: StyleMenu(
        marginT: 0,
        dynamicHeight: true,
        height: null,
        hpadding: 0,
        column: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeaderMenus(),

            PersianCalendarFlow(
              initialStartDate: card().startAt?.toLocal(),
              initialEndDate: card().dueAt?.toLocal(),
              showFooter: true, // نمایش تاریخ و چک‌باکس
              onRangeSelected: (start, end) {
                setState(() {
                  startDate = start;
                  dueDate = end;
                });
              },
            ),
            _buildBtn(onTap: _handleAction, title: "تایید"),
            _buildBtn(
              onTap:_handleRemove,
              title: "حذف",
              color: ThemeHelper.mainText(context),
              bgColor: ThemeHelper.secondBackground(context),
            ),
          ],
        ),
      ),
    );
  }

  void Function()? _handleAction() {
    if (card().dueAt?.toLocal() != dueDate?.toLocal() ||
        card().startAt?.toLocal() != startDate?.toLocal()) {
      dd("start");
      CardModel newCard = card().copyWith(
        dueDate: dueDate,
        startAt: startDate,
        updateStartAt: true,
        updatedueDate: true,
      );
      controller.optimisticUpdateCard(newCard);
      AsyncQueue.addToQueue(
        task: () async {
          await CardService.edit(
            id: card().id.toString(),
            startedAt: startDate,
            dueDate: dueDate,
            updateStartAt: true,
            updateDueDate: true,
          );
        },
      );
    }
    widget.onChangedMenu(0);
    return null;
  }

  void _handleRemove() {
    if (card().dueAt?.toLocal() != null ||
        card().startAt?.toLocal() != null) {
          dd("remove");
      controller.optimisticUpdateCard(
        card().copyWith(
          updateStartAt: true,
          updatedueDate: true,
          dueDate: null,
          startAt: null,
        ),
      );
      AsyncQueue.addToQueue(
        task: () async {
          dd(card().id);
          await CardService.edit(
            id: card().id.toString(),
            updateStartAt: true,
            startedAt: null,
            updateDueDate: true,
            dueDate: null,
          );
        },
      );
    }
    widget.onChangedMenu(0);
  }

  Widget _buildHeaderMenus() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: HeaderMenus(close: () => widget.onChangedMenu(0), title: "تاریخ"),
    );
  }

  Widget _buildBtn({
    required String title,
    required VoidCallback onTap,
    Color? bgColor,
    Color? color
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 4),
      child: MBtn(
        text: title,color: color,
        onprossed: () {
          onTap();
        },
        radius: mSradius,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        backgroundColor: bgColor,
      ),
    );
  }
}
