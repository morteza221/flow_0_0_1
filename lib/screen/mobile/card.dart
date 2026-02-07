import 'package:flow/config.dart';
import 'package:flow/model/card.dart';
import 'package:flow/model/card_member.dart';
import 'package:flow/model/list.dart';
import 'package:flow/model/message.dart';
import 'package:flow/service/card_service.dart';
import 'package:flow/service/message_service.dart';
import 'package:flow/theme/dark_color.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/async_queue.dart';
import 'package:flow/utils/date_convertor.dart';
import 'package:flow/utils/dd.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/utils/message_controller.dart';
import 'package:flow/utils/singelton/user_service.dart';
import 'package:flow/utils/width_a_height_context.dart';
import 'package:flow/widget/card_screen/new_message_input.dart';
import 'package:flow/widget/common/btn.dart';
import 'package:flow/widget/common/icon.dart';
import 'package:flow/widget/menus/relations_w_cards/manager_card_menu.dart';
import 'package:flow/widget/card_screen/message_bubble.dart';
import 'package:flow/widget/common/profile.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/common/text_button.dart';
import 'package:flow/widget/common/text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CardScreen extends StatefulWidget {
  final int cardId;
  final int boardId;

  const CardScreen({super.key, required this.cardId, required this.boardId});

  @override
  State<CardScreen> createState() => _CardScreenState();
}

class _CardScreenState extends State<CardScreen> {
  final MainController mainController = Get.find<MainController>();
  final MessageController messageCtrl = Get.find<MessageController>();
  final TextEditingController _newTitleCardController = TextEditingController();
  final TextEditingController _newDescController = TextEditingController();
  bool showTextFieldCard = false;
  int showMenu = 0;
  double marginTMemberMenu = 0;
  bool showdescField = false;
  MessageModel? messageSelect;
  bool messageEdit = false;

  String get newTitleCard => _newTitleCardController.text.trim();

  @override
  dispose() {
    _newTitleCardController.dispose();
    _newDescController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(      resizeToAvoidBottomInset: true,

      body: Obx(() {
        CardModel? card = mainController.getCardById(widget.cardId);
        Map<ListModel, List<CardModel>> lists = mainController
            .getListsWithCards(widget.boardId);
        List<MessageModel> messages = messageCtrl.getMessagesByCard(
         widget.cardId,
        );
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            // Main menu
            GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
                showTextFieldCard = false;
              },
              behavior: HitTestBehavior.opaque,
              child: Container(color: Colors.black12),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeaderMenus(card!, lists),
                const SizedBox(height: 12),
                card.deletedAt == null
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _buildTitleCard(card),
                            SizedBox(height: 16),
                            _buildRowOptions(),
                            SizedBox(height: 16),
                            _buildDesc(card),
                            SizedBox(height: 24),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                _buildDate(card),
                                SizedBox(width: 16),
                                _buildMember(card),
                              ],
                            ),
                            SizedBox(height: 16),
                            _buildChatContent(messages),
                          ],
                        ),
                      )
                    : Expanded(
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              MTextBtn(
                                onprossed: () {
                                  AsyncQueue.addToQueue(
                                    task: () async {
                                      await CardService.restore(card.id);
                                    },
                                  );
                                },
                                text: "بازگردانی",
                                hpadding: 12,
                                radius: mSradius,
                                color: Colors.blue,
                              ),
                              SizedBox(width: 7),
                              MText(text: "این کارت حذف شده است."),
                            ],
                          ),
                        ),
                      ),
              ],
            ),

            // Move card submenu
            // if (showMenu == 1) _buildMoveCardMenu(lists, card),
            if (showMenu > 0)
              ManagerCardMenu(
                onChangedMenu: (p0) => setState(() {
                  showMenu = p0;
                  marginTMemberMenu = 0;
                  messageSelect = null;
                }),
                showMenu: showMenu,
                lists: lists,
                card: card,
                messageId: messageSelect!.id,
                boardId: widget.boardId,
                marginT: marginTMemberMenu,
              ),
          ],
        );
      }),
    );
  }

  Widget _buildtitleDevs(String text) {
    return Opacity(
      opacity: 0.4,
      child: MText(text: text, fontSize: 12, fontWeight: FontWeight.w200),
    );
  }

  // Header with close button and list info
  Widget _buildHeaderMenus(
    CardModel card,
    Map<ListModel, List<CardModel>> lists,
  ) {
    ListModel list = lists.keys.firstWhere((e) => e.id == card.itemListId);

    return Material(
      borderRadius: BorderRadius.vertical(top: Radius.circular(mLradius)),
      child: Ink(
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(mLradius)),
          color: ThemeHelper.secondBackground(context),
        ),
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left side icons
            MIcon(
              icon: Icons.arrow_back_ios_new_rounded,
              ontap: () => Get.back(),
            ),

            // List name (clickable to show move menu)
            InkWell(
              borderRadius: BorderRadius.circular(mSradius),
              onTap: () => setState(() => showMenu = 1),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 6,
                ),
                child: MText(text: list.title),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Card title and completion checkbox
  Widget _buildTitleCard(CardModel card) {
    dd(card.isComplete);
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Title field or editable text field
        _buildTitleField(card),

        // Completion checkbox
        InkWell(
          borderRadius: BorderRadius.circular(mLradius),
          onTap: () => _toggleCompletion(card),
          hoverColor: ThemeHelper.hover(context),
          child: Ink(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: card.isComplete ? Colors.blue : null,
              shape: BoxShape.circle,
              border: Border.all(
                width: 1.4,
                color: ThemeHelper.border(context),
              ),
            ),
            child: card.isComplete
                ? Icon(Icons.check, size: 14, weight: 1, color: darkColors.icon)
                : null,
          ),
        ),
      ],
    );
  }

  // Title field or editable text field
  Widget _buildTitleField(CardModel card) {
    if (showTextFieldCard) {
      return Row(
        children: [
          // Confirm button
          Material(
            borderRadius: BorderRadius.circular(mSradius),
            color: ThemeHelper.mainBackground(context),
            child: MIcon(
              icon: Icons.check,
              color: Colors.green,
              ontap: () => _editTitle(card),
            ),
          ),

          const SizedBox(width: 2),

          // Cancel button
          Material(
            borderRadius: BorderRadius.circular(mSradius),
            color: ThemeHelper.mainBackground(context),
            child: MIcon(
              icon: Icons.close,
              color: Colors.red,
              ontap: () => setState(() => showTextFieldCard = false),
            ),
          ),

          const SizedBox(width: 7),

          // Text field
          IntrinsicWidth(
            child: SizedBox(
              height: 42,
              child: MTextField(
                controller: _newTitleCardController,
                padding: 16,
                fontSize: 16,
                onSubmitted: (_) => _editTitle(card),
              ),
            ),
          ),
        ],
      );
    } else {
      return InkWell(
        borderRadius: BorderRadius.circular(mSradius),
        onTap: () => _activateTitleEdit(card),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6),
          child: MText(text: card.title, fontSize: 18),
        ),
      );
    }
  }

  Widget _buildRowOptions() {
    Widget optionsButton(title, onprossed) {
      return Container(
        constraints: BoxConstraints(maxWidth: 140),
        decoration: BoxDecoration(
          border: Border.all(color: ThemeHelper.border(context), width: 1),
          borderRadius: BorderRadius.circular(mSradius),
        ),
        child: SizedBox(
          width: _calculateWidth(context),
          child: MBtn(
            text: title,
            radius: mSradius,
            onprossed: onprossed,
            hpadding: 18,
            fontSize: 14,
            backgroundColor: ThemeHelper.mainBackground(context),
          ),
        ),
      );
    }

    return Wrap(
      runSpacing: 12,
      spacing: 2,
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        optionsButton("آرشیو", () => setState(() => showMenu = 5)),
        SizedBox(width: 8),
        optionsButton("تاریخ", () => setState(() => showMenu = 4)),
        SizedBox(width: 8),
        optionsButton("اعضاء", () => setState(() => showMenu = 3)),
        SizedBox(width: 8),
        optionsButton("توضیحات", () => setState(() => showMenu = 2)),
      ],
    );
  }

  Widget _buildDesc(CardModel card) {
    if (card.description != null &&
        card.description != "" &&
        card.description != "null") {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(height: 12),
              _buildtitleDevs("توضیحات"),
              SizedBox(height: 7),
              MText(text: card.description!, textAlign: TextAlign.justify),
            ],
          ),
        ],
      );
    }

    return SizedBox.shrink();
  }

  Widget _buildMember(CardModel card) {
    final List<CardMemberModel> cardMembers = mainController
        .getCardMembersByCard(widget.cardId);
    if (cardMembers.isNotEmpty) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Opacity(
                opacity: 0.4,
                child: MText(
                  text: "اعضا",
                  fontSize: 12,
                  fontWeight: FontWeight.w200,
                ),
              ),
              SizedBox(height: 7),
              Row(
                children: [
                  MIcon(
                    icon: Icons.add,
                    ontap: () {
                      setState(() {
                        showMenu = 3;
                      });
                    },
                    radius: 50,
                    sizeHBox: 32,
                    sizeWBox: 32,
                    bgColor: ThemeHelper.secondBackground(context),
                  ),
                  ...cardMembers.map((e) {
                    return Container(
                      margin: EdgeInsets.only(left: 4),
                      child: Profile(name: e.name),
                    );
                  }),
                ],
              ),
            ],
          ),
        ],
      );
    }

    return SizedBox.shrink();
  }

  // date widget
  Widget _buildDate(CardModel card) {
    // text date
    String dateText() {
      if (card.dueAt != null && card.startAt != null) {
        // هر دو تاریخ وجود دارند
        final startLocal = (card.startAt?.toLocal());
        final dueLocal = (card.dueAt?.toLocal());

        String start = startLocal != null
            ? DateConverter.getJalaaliDayAndMonth(startLocal)
            : "تاریخ شروع";
        String due = dueLocal != null
            ? DateConverter.getJalaaliDayAndMonth(dueLocal)
            : "تاریخ پایان";
        return "$start - $due";
      } else if (card.startAt != null && card.dueAt == null) {
        // فقط تاریخ شروع وجود دارد
        final startLocal = (card.startAt?.toLocal());
        return startLocal != null
            ? "از ${DateConverter.getJalaaliDayAndMonth(startLocal)}"
            : "تاریخ شروع";
      } else if (card.dueAt != null && card.startAt == null) {
        // فقط تاریخ پایان وجود دارد
        final dueLocal = (card.dueAt?.toLocal());
        return dueLocal != null
            ? "تا ${DateConverter.getJalaaliDayAndMonth(dueLocal)}"
            : "تاریخ پایان";
      }

      return "بدون تاریخ";
    }

    // فقط اگر حداقل یکی از تاریخ‌ها وجود داشته باشد نمایش داده شود
    if (card.dueAt != null || card.startAt != null) {
      return Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(mSradius),
            border: Border.all(width: 0.7, color: ThemeHelper.border(context)),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(mSradius),
            onTap: () => setState(() {
              // با کلیک روی تاریخ، منوی ویرایش تاریخ باز شود
              showMenu = 4;
            }),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MText(text: dateText(), fontSize: 13),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: ThemeHelper.icon(context).withAlpha(170),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildChatContent(List<MessageModel> messages) {
    // messages.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _buildtitleDevs("پیام ها"),
        SizedBox(height: 12),
        Column(
          children: [
            for (int i = 0; i < messages.length; i++)
              MessageBubble(
                showDate:
                    i == 0 ||
                    !_isSameDay(
                      messages[i].createdAt.toLocal(),
                      messages[i - 1].createdAt.toLocal(),
                    ),
                onTapEdit: () {
                  setState(() {
                    messageEdit = true;
                    messageSelect = messages[i];
                  });
                },
                onTapDelete: () {
                  setState(() {
                    messageSelect = messages[i];
                    showMenu = 6;
                  });
                },
                message: messages[i],
                isMe: messages[i].senderId == UserService().currentUser?.id,
                boardId: widget.boardId,
              ),
          ],
        ),
        if (messageEdit)
          Container(
            color: ThemeHelper.secondBackground(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  MIcon(
                    icon: Icons.close,
                    ontap: () => setState(() {
                      messageEdit = false;
                    }),
                  ),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          MText(text: "ویرایش پیام", color: Colors.blue),
                          SizedBox(height: 6),
                          MText(
                            text: messageSelect!.content,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                      SizedBox(width: 12),
                      Icon(Icons.edit_rounded, color: Colors.blue, size: 18),
                    ],
                  ),
                ],
              ),
            ),
          ),
        NewMessageInput(
          onCancel: () => setState(() {}),
         initialText : messageEdit ? messageSelect?.content : null,
          onSend: (text) async {
            if (messageEdit && messageSelect != null) {
              final updatedMessage = messageSelect!.copyWith(
                content: text,
                isEdited: true,
                updatedAt: DateTime.now(),
              );

              // 🔹 optimistic update
              messageCtrl.optimisticUpdateMessage(updatedMessage);

              // 🔹 ارسال به سرور
              AsyncQueue.addToQueue(
                task: () async {
                  await MessageService.edit(
                    id: messageSelect!.id.toString(),
                    content: text,
                  );
                },
              );

              setState(() {
                messageEdit = false;
                messageSelect = null;
              });
            } else {
              // ارسال پیام جدید (همون قبلی خودت)
              AsyncQueue.addToQueue(
                task: () async {
                  await MessageService.create(widget.cardId, text);
                },
              );
            }
          },
        ),
      ],
    );
  }

  // Edit card title
  void _editTitle(CardModel card) async {
    if (card.title == newTitleCard) {
      setState(() {
        showTextFieldCard = false;
      });
      return;
    }
    AsyncQueue.addToQueue(
      task: () async {
        await CardService.edit(id: widget.cardId.toString(), title: newTitleCard);
      },
    );
    setState(() => showTextFieldCard = false);
  }

  // Activate title edit mode
  void _activateTitleEdit(CardModel card) {
    setState(() {
      showTextFieldCard = true;
      _newTitleCardController.text = card.title;
    });
  }

  // Toggle card completion status
  void _toggleCompletion(CardModel card) async {
    bool isComplete = !card.isComplete;

    // mainController.optimisticUpdateCard(card.copyWith(isComplete: isComplete));

    AsyncQueue.addToQueue(
      task: () async {
        await CardService.edit(id: widget.cardId.toString(), isComplete: isComplete);
      },
    );
  }

  // Calculate menu width based on screen size
  double _calculateWidth(BuildContext context) {
    final screenWidth = widthContext(context);

    if (screenWidth > 1120) {
      return 1080;
    } else if (screenWidth > 640) {
      return 600;
    }
    return screenWidth - 48;
  }

  double _calculateWidthOption() {
    switch (_calculateWidth(context)) {
      case 1080:
        return 1080 / 6;
      case 600:
        return 600 / 4;
      default:
        return 140;
    }
  }

  // متد کمکی برای تشخیص نمایش تاریخ
  bool _shouldShowDate(List<MessageModel> messages, int index) {
    // اولین پیام همیشه تاریخ نشون بده
    if (index == 0) return true;

    final currentMessage = messages[index];
    final previousMessage = messages[index - 1];

    // اگر روزشون متفاوته، تاریخ نشون بده
    return !_isSameDay(
      currentMessage.createdAt.toLocal(),
      previousMessage.createdAt.toLocal(),
    );
  }

  // بررسی آیا دو تاریخ در یک روز هستند
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
