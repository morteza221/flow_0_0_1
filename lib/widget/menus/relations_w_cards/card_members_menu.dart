import 'package:flow/config.dart';
import 'package:flow/model/board.dart';
import 'package:flow/model/board_member.dart';
import 'package:flow/model/card.dart';
import 'package:flow/model/card_member.dart';
import 'package:flow/model/team_members.dart';
import 'package:flow/service/card_member.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/async_queue.dart';
import 'package:flow/utils/check_access.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/utils/width_a_height_context.dart';
import 'package:flow/widget/menus/common/header_menus.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flow/widget/common/profile.dart';
import 'package:flow/widget/common/scrollbar_side.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/common/text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CardMembersMenu extends StatefulWidget {
  final Function(int) onChangedMenu;
  final CardModel card;
  final int boardId;
  final double? marginT;
  const CardMembersMenu({
    super.key,
    required this.onChangedMenu,
    required this.card,
    required this.boardId,  this.marginT,
  });

  @override
  State<CardMembersMenu> createState() => _CardMembersMenuState();
}

class _CardMembersMenuState extends State<CardMembersMenu> {
  final TextEditingController _searchController = TextEditingController();
  final MainController controller = Get.find<MainController>();
  // final Set<String> _pendingOperations = {};
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final List<CardMemberModel> cardMembers = controller.getCardMembersByCard(
        widget.card.id,
      );
      final BoardModel? board = controller.getBoardById(widget.boardId);
      bool checkAccess = CheckAccess.canEditCard(widget.boardId);
      final List<TeamMemberModel> teamMembers = controller.getTeamMembersByTeam(
        board!.teamId,
      );
      final List<BoardMemberModel> boardMembers = controller
          .getBoardMembersByBoard(widget.boardId);

      // اعضای برد که در کارت نیستند
      final boardMembersNotInCard = boardMembers.where((boardMember) {
        return !cardMembers.any(
          (cardMember) => cardMember.memberId == boardMember.userId,
        );
      }).toList();

      // اعضای تیم که در کارت نیستند (و اگر برد public باشد)
      final teamMembersNotInCard = teamMembers.where((teamMember) {
        final isNotInCard = !cardMembers.any(
          (cardMember) => cardMember.memberId == teamMember.userid,
        );
        final isNotInBoard = !boardMembers.any(
          (boardMember) => boardMember.userId == teamMember.userid,
        );
        return isNotInCard &&
            isNotInBoard &&
            (board.visibility == "public" || board.visibility == "team");
      }).toList();

      // اعمال فیلتر جستجو
      final filteredCardMembers = _searchQuery.isEmpty
          ? cardMembers
          : cardMembers
                .where(
                  (member) => member.name.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  ),
                  // || member.memberId.toLowerCase().contains(
                  //   _searchQuery.toLowerCase(),
                  // ),
                )
                .toList();

      final filteredBoardMembers = _searchQuery.isEmpty
          ? boardMembersNotInCard
          : boardMembersNotInCard
                .where(
                  (member) => member.name.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  ),
                  //|| member.userId.toLowerCase().contains(
                  //   _searchQuery.toLowerCase(),
                  // ),
                )
                .toList();

      final filteredTeamMembers = _searchQuery.isEmpty
          ? teamMembersNotInCard
          : teamMembersNotInCard
                .where(
                  (member) => member.name.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  ), // ||
                  // member.userid.toLowerCase().contains(
                  //   _searchQuery.toLowerCase(),
                  // ),
                )
                .toList();

      int countMembers =
          filteredCardMembers.length +
          filteredBoardMembers.length +
          filteredTeamMembers.length;

      return Center(child: _buildMenu(countMembers, filteredCardMembers, filteredBoardMembers, filteredTeamMembers, checkAccess),);
    });
  }

  Widget _buildMenu(
    countMembers,
    filteredCardMembers,
    filteredBoardMembers,
    filteredTeamMembers,
    checkAccess,
  ) {
    return StyleMenu(
      marginT:48,
      dynamicHeight: true,
      hpadding: 0,
      column: Container(
        constraints: BoxConstraints(maxHeight: heightContext(context) - 100),
        child: MScrollBar(
          verticalThickness: 8,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeaderMenus(),
              _buildSearchField(),

              if (_searchQuery.isNotEmpty && countMembers == 0) ...[
                SizedBox(height: 20),
                Center(
                  child: Opacity(
                    opacity: 0.5,
                    child: MText(text: "کاربری با این نام یافت نشد"),
                  ),
                ),
                SizedBox(height: 20),
              ] else
                heightContext(context) - 300 > 410 && countMembers > 8
                    ? SizedBox(
                        height: 410,
                        child: MScrollBar(
                          child: _buildMainDev(
                            filteredCardMembers,
                            filteredBoardMembers,
                            filteredTeamMembers,
                            checkAccess,
                          ),
                        ),
                      )
                    : _buildMainDev(
                        filteredCardMembers,
                        filteredBoardMembers,
                        filteredTeamMembers,
                        checkAccess,
                      ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderMenus() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: HeaderMenus(
        close: () => widget.onChangedMenu(0),
        title: "اعضاء کارت",
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: SizedBox(
        height: 36,
        child: MTextField(
          controller: _searchController,
          vPadding: 12,
          fontSize: 14,
          maxLines: 1,
          radius: mSradius,
          autofocus: false,
          hint: "جستجو نام کاربری...",
          textAlign: TextAlign.right,
          onChanged: (value) {
            setState(() {
              _searchQuery = value.trim();
            });
          },
        ),
      ),
    );
  }

  Widget _buildMainDev(
    List<CardMemberModel> cardMembers,
    List<BoardMemberModel> boardMembersNotInCard,
    List<TeamMemberModel> teamMembersNotInCard,
    bool checkAccess,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // اعضای فعلی کارت
        if (cardMembers.isNotEmpty) ...[
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Opacity(opacity: 0.5, child: MText(text: "اعضای کارت")),
              ),
            ],
          ),
          SizedBox(height: 4),
          ...cardMembers.map(
            (e) => _buildCardMemberUi(
              userId: e.memberId,
              name: e.name,
              isMember: true,
              checkAccess: checkAccess,
              onTap: () => _removeMemberFromCard(e),
            ),
          ),
        ],

        // اعضای برد که در کارت نیستند
        if (boardMembersNotInCard.isNotEmpty) ...[
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Opacity(opacity: 0.5, child: MText(text: "اعضای تخته")),
              ),
            ],
          ),
          SizedBox(height: 4),
          ...boardMembersNotInCard.map(
            (e) => _buildCardMemberUi(
              userId: e.userId,
              name: e.name,
              isMember: false,
              checkAccess: checkAccess,
              onTap: () => _addMemberToCard(userId: e.userId, userName: e.name),
            ),
          ),
        ],

        // اعضای تیم که در کارت نیستند (اگر برد public باشد)
        if (teamMembersNotInCard.isNotEmpty) ...[
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Opacity(opacity: 0.5, child: MText(text: "اعضای تیم")),
              ),
            ],
          ),
          ...teamMembersNotInCard.map(
            (e) => _buildCardMemberUi(
              userId: e.userid,
              name: e.name,
              isMember: false,
              checkAccess: checkAccess,
              onTap: () => _addMemberToCard(userId: e.userid, userName: e.name),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCardMemberUi({
    required int userId,
    required String name,
    required bool isMember,
    required bool checkAccess,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: checkAccess ? onTap : null,
      child: Padding(
        padding: const EdgeInsets.only(right: 16.0, left: 24),
        child: SizedBox(
          height: 40,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (isMember)
                Icon(Icons.close, color: ThemeHelper.icon(context), size: 20)
              else
                const SizedBox.shrink(),
              Row(
                children: [
                  MText(text: name),
                  const SizedBox(width: 8),
                  Profile(name: name, size: 30, fontsize: 14),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addMemberToCard({
    required int userId,
    required String userName,
  }) async {
    // final String operationKey = 'add_$userId';

    // 1. Optimistic UI update
    // _pendingOperations.add(operationKey);
    // setState(() {});

    // ایجاد عضو کارت جدید
    final newCardMember = CardMemberModel(
      id: DateTime.now().millisecondsSinceEpoch,
      name: userName,
      memberId: userId,
      cardId: widget.card.id,
      joinedAt: DateTime.now(),
    );

    // اضافه کردن به لیست در کنترلر
    controller.addOrUpdateCardMember(newCardMember);

    // 2. ارسال درخواست به API
    await AsyncQueue.addToQueue(
      task: () async {
        CardMemberService.addMember(cardId: widget.card.id.toString(), memberId: userId.toString());
      },
      onSuccess: () {
        controller.removeCardMember(newCardMember.id);
      },
      onError: (e) {
        controller.removeCardMember(newCardMember.id);
      },
    );
  }

  void _removeMemberFromCard(CardMemberModel member) async {
    // final String operationKey = 'remove_${member.id}';

    // 1. ذخیره نسخه پشتیبان
    // final memberBackup = member;

    // 2. Optimistic UI update
    // _pendingOperations.add(operationKey);
    // setState(() {});

    // حذف از لیست در کنترلر
    controller.removeCardMember(member.id);

    // 3. ارسال درخواست به API
    await AsyncQueue.addToQueue(
      task: () async {
        await CardMemberService.removeMember(
          cardId: widget.card.id.toString(),
          memberId: member.memberId.toString(),
        );
      },
    );
  }
}
