import 'package:flow/config.dart';
import 'package:flow/model/card.dart';
import 'package:flow/model/list.dart';
import 'package:flow/service/card_service.dart';
import 'package:flow/service/list_service.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/async_queue.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/widget/common/alert.dart';
import 'package:flow/widget/common/btn.dart';
import 'package:flow/widget/board_screen/card.dart';
import 'package:flow/widget/common/icon.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/common/text_button.dart';
import 'package:flow/widget/common/text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ListUi extends StatefulWidget {
  final ListModel list;
  final Function(String?) archiveList;
  final Function(int) onChangedMenu;
  final Function(int?) selectedCardId;

  const ListUi({
    super.key,
    required this.archiveList,
    required this.list,
    required this.onChangedMenu,
    required this.selectedCardId,
  });

  @override
  State<ListUi> createState() => _ListUiState();
}

class _ListUiState extends State<ListUi> {
  final MainController controller = Get.find<MainController>();
  final TextEditingController _cardTitleController = TextEditingController();
  final TextEditingController _listTitleController = TextEditingController();

  String get listTitle => _listTitleController.text.trim();
  String get cardTitle => _cardTitleController.text.trim();

  bool showTextFieldCard = false;
  bool showTextFieldList = false;

  @override
  void dispose() {
    _cardTitleController.dispose();
    _listTitleController.dispose();
    super.dispose();
  }

  /// ==================== UI BUILDERS ====================
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: DragTarget<CardModel>(
        onAcceptWithDetails: (DragTargetDetails<CardModel> details) {
          _handleCardDrop(details.data);
        },
        builder: (context, candidateData, rejectedData) {
          return Container(
            width: 280,
            decoration: BoxDecoration(
              color: ThemeHelper.mainBackground(context),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(),
                _buildCardsList(),
                _buildAddCardSection(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    Widget buildEditTitle() {
      return Padding(
        padding: const EdgeInsets.only(
          left: 12.0,
          right: 12,
          top: 12,
          bottom: 6,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: SizedBox(
                height: 36,
                child: MTextField(
                  controller: _listTitleController,
                  fontSize: 14,
                  onSubmitted: (p0) {
                    setState(() {
                      showTextFieldList = false;
                    });
                  },
                ),
              ),
            ),
            SizedBox(width: 4),
            Row(
              children: [
                Material(
                  color: ThemeHelper.mainBackground(context),
                  child: MIcon(
                    icon: Icons.close,
                    color: Colors.red,
                    ontap: () {
                      setState(() {
                        showTextFieldList = false;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 2),
                Material(
                  color: ThemeHelper.mainBackground(context),
                  child: MIcon(
                    icon: Icons.check,
                    color: Colors.green,
                    ontap: () {
                      _updateListTitle();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    Widget buildShowTitle() {
      return Padding(
        padding: const EdgeInsets.only(
          left: 12.0,
          right: 12,
          top: 12,
          bottom: 6,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: SizedBox(
                height: 36,
                child: MTextBtn(
                  text: widget.list.title,
                  fontWeight: FontWeight.w500,
                  onprossed: () => setState(() {
                    showTextFieldList = true;
                    _listTitleController.text = widget.list.title;
                  }),
                ),
              ),
            ),

            Row(
              children: [
                Material(
                  color: ThemeHelper.mainBackground(context),
                  child: MIcon(
                    icon: Icons.add,
                    ontap: () => setState(() => showTextFieldCard = true),
                  ),
                ),
                const SizedBox(width: 2),
                Material(
                  color: ThemeHelper.mainBackground(context),
                  child: MIcon(
                    icon: Icons.close,
                    ontap: () {
                      _archiveList();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return showTextFieldList ? buildEditTitle() : buildShowTitle();
  }

  Widget _buildCardsList() {
    return Obx(() {
      final cards = controller
          .getCardsByList(widget.list.id)
          .where((c) => c.deletedAt == null)
          .toList();

      // مرتب‌سازی بر اساس position
      cards.sort((a, b) => a.position.compareTo(b.position));

      if (cards.isEmpty) {
        return _buildEmptyState();
      }

      return ListView.builder(
        shrinkWrap: true,
        physics: const ClampingScrollPhysics(),
        itemCount: cards.length,
        itemBuilder: (context, index) {
          final card = cards[index];
          return LongPressDraggable<CardModel>(
            data: card,
            feedback: Material(
              elevation: 8,
              color: ThemeHelper.secondBackground(context),
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 260,
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Opacity(
                    opacity: 0.4,
                    child: CardWidget(
                      card: card,
                      onChangedMenu: widget.onChangedMenu,
                      selectedCardId: widget.selectedCardId,
                    ),
                  ),
                ),
              ),
            ),
            childWhenDragging: Opacity(
              opacity: 0.3,
              child: CardWidget(
                card: card,
                onChangedMenu: widget.onChangedMenu,
                selectedCardId: widget.selectedCardId,
              ),
            ),
            hapticFeedbackOnStart: true,
            delay: const Duration(milliseconds: 200),
            child: CardWidget(
              card: card,
              onChangedMenu: widget.onChangedMenu,
              selectedCardId: widget.selectedCardId,
            ),
          );
        },
      );
    });
  }

  Widget _buildEmptyState() {
    return SizedBox(
      height: 28,
      child: Center(
        child: MText(
          text: "هنوز کارتی وجود نداره",
          color: ThemeHelper.secondText(context),
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildAddCardSection() {
    if (showTextFieldCard) {
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            SizedBox(
              height: 36,
              child: MTextField(
                autofocus: true,
                controller: _cardTitleController,
                inputType: TextInputType.text,
                hint: "عنوان کارت",
                maxLines: 1,
                radius: mSradius,
                directionality: TextDirection.rtl,
                textAlign: TextAlign.right,
                onSubmitted: (p0) {
                  if (cardTitle.isNotEmpty) {
                    _saveNewCard();
                  }
                  setState(() {
                    showTextFieldCard = false;
                  });
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: MBtn(
                    text: "ذخیره",
                    fontSize: 16,
                    onprossed: () async {
                      if (cardTitle.isNotEmpty) {
                        await _saveNewCard();
                      }
                    },
                    radius: mSradius,
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: ThemeHelper.mainBackground(context),
                  child: MIcon(
                    icon: Icons.close,
                    ontap: () => setState(() => showTextFieldCard = false),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Material(
        color: ThemeHelper.mainBackground(context),
        child: MTextBtn(
          onprossed: () => setState(() => showTextFieldCard = true),
          text: "افزودن کارت",
          radius: mSradius,
        ),
      ),
    );
  }

  /// ==================== BUSINESS LOGIC ====================
  void _handleCardDrop(CardModel draggedCard) {
    // اگر کارت قبلاً در همین لیست است، کاری نکن
    final currentListCards = controller.getCardsByList(widget.list.id);
    if (currentListCards.any((c) => c.id == draggedCard.id)) return;

    // به‌روزرسانی اپتیمایستیک
    controller.updateCardList(draggedCard.id, widget.list.id);

    // ارسال به سرور
    _updateCardInServer(draggedCard);

    print('کارت ${draggedCard.title} به لیست ${widget.list.title} منتقل شد');
  }

  void _updateCardInServer(CardModel card) async {
    try {
      // به‌روزرسانی کارت در سرور
      // باید CardService.edit را با پارامترهای مناسب صدا بزنید
      await CardService.move(
        cardId: card.id.toString(),
        listId: widget.list.id.toString(),
        position: "0",

        // دیگر فیلدهای مورد نیاز
      );
    } catch (e) {
      print('خطا در آپدیت کارت: $e');
    }
  }

  Future<void> _saveNewCard() async {
    if (cardTitle.isEmpty) return;

    // ایجاد کارت جدید در سرور
    AsyncQueue.addToQueue(
      task: () async {
        await CardService.create(widget.list.id, cardTitle);
      },
    );

    _cardTitleController.clear();
    setState(() => showTextFieldCard = false);
  }

  void _updateListTitle() async {
    if (listTitle.isEmpty) return;

    // به‌روزرسانی اپتیمایستیک
    final updatedList = widget.list.copyWith(title: listTitle);
    controller.hive.saveList(updatedList);

    // ارسال به سرور
    AsyncQueue.addToQueue(
      task: () async {
        await ListService.edit(widget.list.id.toString(), listTitle);
      },
    );

    setState(() => showTextFieldList = false);
  }

  void _archiveList() async {
    // ایجاد نسخه آرشیو شده
    final archivedList = widget.list.copyWith(deletedAt: DateTime.now());

    // ذخیره در Hive (اپتیمایستیک)
    controller.hive.saveList(archivedList);

    // ارسال به سرور
    AsyncQueue.addToQueue(
      task: () async {
        await ListService.archived(widget.list.id.toString());
      },
    );

    // نمایش پیام موفقیت
    MAlert.show(
      context: context,
      message: 'لیست "${widget.list.title}" آرشیو شد',
      type: "success",
    );
  }
}
