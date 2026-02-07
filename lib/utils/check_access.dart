import 'package:flow/model/board.dart';
import 'package:flow/model/team.dart';
import 'package:flow/model/team_members.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/utils/singelton/user_service.dart';
import 'package:get/get.dart';

class CheckAccess {
  static final MainController _controller = Get.find<MainController>();

  // ================= TEAM =================

  /// فقط Owner می‌تواند تیم را حذف کند
  static bool deleteTeam(TeamModel team) {
    return team.roleUser == "owner";
  }

  /// Owner و Admin تیم
  static bool editTeam(int teamId) {
    final team = _controller.getTeamById(teamId);
    if (team == null) return false;

    return team.roleUser == "owner" || team.roleUser == "admin";
  }

  /// افزودن عضو به تیم
  static bool addTeamMember(int teamId) {
    return editTeam(teamId);
  }

  /// بررسی آیا کاربر می‌تواند عضو را از تیم حذف کند
  static bool canRemoveTeamMember({
    required TeamModel team,
    required TeamMemberModel targetMember,
  }) {
    final currentUser = UserService().currentUser!;
    final currentUserId = currentUser.id;
    final targetUserId = targetMember.userid;

    // 1. کاربر می‌تواند خودش را حذف کند (خروج از تیم)
    if (currentUserId == targetUserId) {
      // اما مالک نمی‌تواند خودش را حذف کند
      if (currentUserId == team.ownerId) {
        return false;
      }
      return true;
    }

    // 2. مالک می‌تواند هر کسی را حذف کند (به جز خودش که در بالا چک شد)
    if (team.roleUser=="owner") {
      return true;
    }

    // 3. مدیر می‌تواند فقط کاربران عادی (member) را حذف کند
    final currentUserRole = team.roleUser;
    if (currentUserRole == "admin" && targetMember.role == "member") {
      return true;
    }

    return false;
  }

  /// بررسی آیا کاربر می‌تواند نقش عضو را تغییر دهد
  static bool canChangeTeamMemberRole({
    required TeamModel team,
    required TeamMemberModel targetMember,
  }) {
    final currentUser = UserService().currentUser!;
    final currentUserId = currentUser.id;
    final targetUserId = targetMember.userid;

    // 1. فقط مالک می‌تواند نقش اعضا را تغییر دهد
    if (team.roleUser!="owner") {
      return false;
    }

    // 2. مالک نمی‌تواند نقش خودش را تغییر دهد
    if (currentUserId == targetUserId) {
      return false;
    }
    return true;
  }

  // ================= BOARD =================

  /// ویرایش برد
  static bool editBoard(int boardId) {
    final board = _controller.getBoardById(boardId);
    if (board == null) return false;

    final team = _controller.getTeamById(board.teamId);

    if (board.role == "admin") return true;
    if (team?.roleUser == "owner") return true;
    if (team?.roleUser == "admin") return true;

    return false;
  }

  /// حذف برد
  static bool deleteBoard(int boardId) {
    final board = _controller.getBoardById(boardId);
    if (board == null) return false;

    final team = _controller.getTeamById(board.teamId);

    return team?.roleUser == "owner" || team?.roleUser == "admin";
  }

  /// افزودن عضو به برد
  static bool addBoardMember(int boardId) {
    return editBoard(boardId);
  }

  /// تغییر نقش عضو برد
  static bool changeBoardMemberRole(int boardId) {
    return editBoard(boardId);
  }

  /// خروج از برد (همه می‌توانند)
  static bool leaveBoard() => true;

  // ================= CARD =================

  /// ایجاد کارت
  static bool createCard(int boardId) {
    return editBoard(boardId);
  }

  /// ویرایش کارت
  static bool editCard({
    required bool isBoardAdmin,
    required bool isCardMember,
  }) {
    return isBoardAdmin || isCardMember;
  }

  /// حذف کارت
  static bool canEditCard(int boardId) {
    final currentUserId = UserService().currentUser!.id;

    BoardModel? board = _controller.getBoardById(boardId);
    if (board == null) return false;

    // 1. چک کن کاربر عضو برد هست
    bool isBoardMember = _controller
        .getBoardMembersByBoard(boardId)
        .any((member) => member.userId == currentUserId);

    if (isBoardMember) return true; // عضو برد هست → اجازه داره

    // 2. اگر عضو برد نیست، بر اساس visibility چک کن
    switch (board.visibility) {
      case "private":
        // فقط اعضای برد (که در بالا چک شد)
        return false;

      case "team":
      case "public":
        bool isTeamMember = _controller
            .getTeamMembersByTeam(board.teamId)
            .any((member) => member.userid == currentUserId);

        return isTeamMember;

      default:
        return false;
    }
  }

  /// افزودن عضو به کارت
  static bool addCardMember(int boardId) {
    return editBoard(boardId);
  }
}
