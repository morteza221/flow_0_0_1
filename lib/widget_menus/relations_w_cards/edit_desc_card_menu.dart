import 'package:flow/config.dart';
import 'package:flow/model/card.dart';
import 'package:flow/service/card_service.dart';
import 'package:flow/utils/async_queue.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/widget/common/btn.dart';
import 'package:flow/widget/common/text_field.dart';
import 'package:flow/widget/menus/common/header_menus.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EditDescCardMenu extends StatelessWidget {
  final Function(int) onChangedMenu;
  final CardModel card;
  EditDescCardMenu({
    super.key,
    required this.onChangedMenu,
    required this.card,
  });

  final TextEditingController _newDescController = TextEditingController();
   String get _newDesc=> _newDescController.text.trim();
  String cardDesc() {
    return card.description == null ||card.description == "null"? "" : card.description!;
  }

  @override
  Widget build(BuildContext context) {
    _newDescController.text = cardDesc();
    return StyleMenu(
      marginT: 200,
      height: 264,
      column: Column(
        children: [
          _buildHeaderMenus(),
          _buildTextField(),
          SizedBox(height: 12),
          _buildBtn(),
          SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildHeaderMenus() {
    return HeaderMenus(close: () => onChangedMenu(0), title: "ویرایش توضیحات");
  }

  Widget _buildTextField() {
    return SizedBox(
      height: 160,
      child: MTextField(
        controller: _newDescController,
        vPadding: 12,
        fontSize: 14,
        inputType: TextInputType.text,
        directionality: TextDirection.rtl,
        textAlign: TextAlign.right,
        maxLines: 6,
        minLines: 6,
        maxLength: 250,
        radius: mSradius,
      ),
    );
  }

  Widget _buildBtn() {
    return MBtn(
      text: "تایید",
      fontSize: 14,
      radius: mSradius,
      backgroundColor: Colors.green,
      onprossed: () {
        onChangedMenu(0);
        AsyncQueue.addToQueue(
          task: () async {
            await CardService.edit(
              desc:_newDesc,
              id: card.id.toString(),
            );
          },
        );
        Get.find<MainController>().optimisticUpdateCard(
          card.copyWith(description: _newDesc),
        );
      },
    );
  }
}
