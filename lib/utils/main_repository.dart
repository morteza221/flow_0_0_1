import 'package:flow/model/activities.dart';
import 'package:flow/model/board.dart';
import 'package:flow/model/board_member.dart';
import 'package:flow/model/card.dart';
import 'package:flow/model/card_member.dart';
import 'package:flow/model/list.dart';
import 'package:flow/model/team.dart';
import 'package:flow/model/team_members.dart';
import 'package:get/get.dart';

class MainRepository {
  static final MainRepository _instance = MainRepository._internal();
  factory MainRepository() => _instance;
  MainRepository._internal();

  // ==================== متغیرهای Observable ====================

  // تیم‌ها
  final RxList<TeamModel> teams = <TeamModel>[].obs;
  final RxMap<int, TeamModel> teamsMap = <int, TeamModel>{}.obs; // String → int

  // اعضای تیم
  final RxMap<int, TeamMemberModel> teamMembersMap = <int, TeamMemberModel>{}.obs; // String → int
  final RxMap<int, List<TeamMemberModel>> teamMembersByTeam = <int, List<TeamMemberModel>>{}.obs; // String → int

  // بردها
  final RxMap<int, List<BoardModel>> boardsByTeam = <int, List<BoardModel>>{}.obs; // String → int
  final RxMap<int, BoardModel> boardsMap = <int, BoardModel>{}.obs; // String → int

  // لیست‌ها
  final RxMap<int, List<ListModel>> listsByBoard = <int, List<ListModel>>{}.obs; // String → int
  final RxMap<int, ListModel> listsMap = <int, ListModel>{}.obs; // String → int

  // کارت‌ها
  final RxMap<int, List<CardModel>> cardsByList = <int, List<CardModel>>{}.obs; // String → int
  final RxMap<int, CardModel> cardsMap = <int, CardModel>{}.obs; // String → int

  // کارت ممبرها
  final RxMap<int, List<CardMemberModel>> cardMembersByCard = <int, List<CardMemberModel>>{}.obs; // String → int
  final RxMap<int, CardMemberModel> cardMembersMap = <int, CardMemberModel>{}.obs; // String → int

  // فعالیت‌ها
  final RxMap<int, List<ActivityModel>> activitiesByCard = <int, List<ActivityModel>>{}.obs; // String → int
  final RxMap<int, List<ActivityModel>> activitiesByBoard = <int, List<ActivityModel>>{}.obs; // String → int
  final RxMap<int, ActivityModel> activitiesMap = <int, ActivityModel>{}.obs; // String → int

  // اعضای برد
  final RxMap<int, List<BoardMemberModel>> boardMembersByBoard = <int, List<BoardMemberModel>>{}.obs; // String → int
  final RxMap<int, BoardMemberModel> boardMembersMap = <int, BoardMemberModel>{}.obs; // String → int

  // تیم فعلی
  final Rx<TeamModel?> currentTeam = Rx<TeamModel?>(null);

  // syncToken
  final RxInt syncToken = 0.obs;

  // ==================== متدهای کمکی ====================

  List<BoardModel> getAllStarredBoards() {
    return boardsMap.values.where((board) => board.isStarred!).toList();
  }

  // اصلاح: پارامتر String → int
  List<BoardModel> getBoardsByTeam(int teamId) { // String → int
    return boardsByTeam[teamId] ?? [];
  }

  // تیم‌ها با بردهایشان
  Map<TeamModel, List<BoardModel>> getTeamsWithBoards() {
    final Map<TeamModel, List<BoardModel>> result = {};
    for (final team in teams) {
      result[team] = getBoardsByTeam(team.id); // .toString() حذف شد
    }
    return result;
  }

  // لیست‌های یک برد با کارت‌هایشان - اصلاح: String → int
  Map<ListModel, List<CardModel>> getListsWithCards(int boardId) { // String → int
    final Map<ListModel, List<CardModel>> result = {};
    final lists = listsByBoard[boardId] ?? [];
    for (final list in lists) {
      result[list] = cardsByList[list.id] ?? []; // list.id از int است
    }
    return result;
  }

  // کارت‌های آرشیو شده یک برد - اصلاح: String → int
  List<CardModel> getArchivedCardsByBoard(int boardId) { // String → int
    final allCards = cardsMap.values
        .where((card) => card.deletedAt != null)
        .toList();
    final listsInBoard =
        listsByBoard[boardId]?.map((list) => list.id).toSet() ?? {};
    return allCards
        .where((card) => listsInBoard.contains(card.itemListId))
        .toList();
  }

  // لیست‌های آرشیو شده یک برد - اصلاح: String → int
  List<ListModel> getArchivedListsByBoard(int boardId) { // String → int
    return (listsByBoard[boardId] ?? [])
        .where((list) => list.deletedAt != null)
        .toList();
  }

  // فعالیت‌های یک برد - اصلاح: String → int
  List<ActivityModel> getActivitiesByBoard(int boardId) { // String → int
    return activitiesByBoard[boardId] ?? [];
  }

  // فعالیت‌های یک کارت - اصلاح: String → int
  List<ActivityModel> getActivitiesByCard(int cardId) { // String → int
    return activitiesByCard[cardId] ?? [];
  }

  // دریافت کارت با ایدی - اصلاح: String → int
  CardModel? getCardById(int cardId) { // String → int
    return cardsMap[cardId];
  }

  // بردهای آرشیو شده یک تیم - اصلاح: String → int
  List<BoardModel> getArchivedBoardsByTeam(int teamId) { // String → int
    return (boardsByTeam[teamId] ?? [])
        .where((board) => board.deletedAt != null)
        .toList();
  }

  // ==================== متدهای جدید ====================

  // گرفتن اعضای یک کارت - اصلاح: String → int
  List<CardMemberModel> getCardMembersByCard(int cardId) { // String → int
    return cardMembersByCard[cardId] ?? [];
  }

  // گرفتن همه کارت‌هایی که یک کاربر عضو آنهاست - اصلاح: String → int
  List<CardModel> getCardsByUserMember(int userId) { // String → int
    final List<CardModel> result = [];
    for (final cardMember in cardMembersMap.values) {
      final card = cardsMap[cardMember.cardId];
      if (card != null) {
        result.add(card);
      }
    }
    return result;
  }

  // حذف تمامی کارت ممبرهای یک کارت - اصلاح: String → int
  void removeAllCardMembersByCard(int cardId) { // String → int
    final members = cardMembersByCard[cardId] ?? [];
    for (final member in members) {
      cardMembersMap.remove(member.id);
    }
    cardMembersByCard.remove(cardId);
  }

  // حذف تمامی کارت ممبرهای یک برد - اصلاح: String → int
  void removeAllCardMembersByBoard(int boardId) { // String → int
    final List<CardModel> cardsInBoard = [];

    // پیدا کردن همه کارت‌های این برد
    final lists = listsByBoard[boardId] ?? [];
    for (final list in lists) {
      final cards = cardsByList[list.id] ?? [];
      cardsInBoard.addAll(cards);
    }

    // حذف کارت ممبرهای هر کارت
    for (final card in cardsInBoard) {
      removeAllCardMembersByCard(card.id);
    }
  }

  // ==================== متدهای جدید درخواستی ====================

  // 1. گرفتن تیم با آی‌دی - اصلاح: String → int
  TeamModel? getTeamById(int teamId) { // String → int
    return teamsMap[teamId];
  }

  // 2. گرفتن همه تیم‌ها با بردهایشان (هر تیم شامل لیستی از بردها)
  Map<int, Map<String, dynamic>> getAllTeamsWithBoards() { // String → int
    final result = <int, Map<String, dynamic>>{};
    for (final team in teams) {
      result[team.id] = {
        'team': team, 
        'boards': getBoardsByTeam(team.id) // .toString() حذف شد
      };
    }
    return result;
  }

  // 3. گرفتن برد با آی‌دی - اصلاح: String → int
  BoardModel? getBoardById(int boardId) { // String → int
    return boardsMap[boardId];
  }

  // 4. گرفتن همه لیست‌های یک برد با کارت‌هایشان - اصلاح: String → int
  Map<int, Map<String, dynamic>> getBoardListsWithCards(int boardId) { // String → int
    final result = <int, Map<String, dynamic>>{};
    final lists = listsByBoard[boardId] ?? [];

    for (final list in lists) {
      result[list.id] = {
        'list': list, 
        'cards': cardsByList[list.id] ?? []
      };
    }
    return result;
  }

  // ==================== متدهای کمکی اضافی ====================

  // گرفتن بردهای یک تیم - اصلاح: String → int
  List<BoardModel> getTeamBoards(int teamId) { // String → int
    return boardsByTeam[teamId] ?? [];
  }

  // گرفتن لیست‌های یک برد - اصلاح: String → int
  List<ListModel> getBoardLists(int boardId) { // String → int
    return listsByBoard[boardId] ?? [];
  }

  // گرفتن کارت‌های یک لیست - اصلاح: String → int
  List<CardModel> getListCards(int listId) { // String → int
    return cardsByList[listId] ?? [];
  }
}