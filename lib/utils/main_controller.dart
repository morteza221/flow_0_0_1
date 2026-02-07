import 'dart:async';
import 'package:flow/config.dart';
import 'package:flow/model/activities.dart';
import 'package:flow/model/board.dart';
import 'package:flow/model/board_member.dart';
import 'package:flow/model/card.dart';
import 'package:flow/model/card_member.dart';
import 'package:flow/model/delete_item.dart';
import 'package:flow/model/list.dart';
import 'package:flow/model/team.dart';
import 'package:flow/model/background_board.dart';
import 'package:flow/model/team_members.dart';
import 'package:flow/model/changes.dart';
import 'package:flow/service/polling.dart';
import 'package:flow/service/team.dart';
import 'package:flow/utils/main_repository.dart';
import 'package:get/get.dart';

class MainController extends GetxController {
  final MainRepository repo = MainRepository();
  Timer? _pollTimer;

  // =============== INITIALIZATION ===============

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    await loadInitialData();
    _startPolling();
  }

  @override
  void onClose() {
    _pollTimer?.cancel();
    _pollTimer = null;
    print('🛑 Polling stopped');
    super.onClose();
  }

  // =============== DATA LOADING ===============

  Future<void> loadInitialData() async {
    try {
      final changes = await PollingService.fetchChangesMainData(0);
      repo.syncToken.value = changes.syncToken;

      // پردازش داده‌های اولیه
      repo.teams.value = changes.teams;

      for (var teamMember in changes.teamMembers) {
        addOrUpdateTeamMember(teamMember);
      }

      for (var board in changes.boards) {
        _addOrUpdateBoard(board);
      }

      for (var list in changes.lists) {
        addOrUpdateList(list);
      }

      for (var card in changes.cards) {
        _addOrUpdateCard(card);
      }

      for (var cardMember in changes.cardMembers) {
        addOrUpdateCardMember(cardMember);
      }

      for (var activity in changes.activities) {
        _addOrUpdateActivity(activity);
      }

      for (var boardMember in changes.boardMembers) {
        addOrUpdateBoardMember(boardMember);
      }

      _processDeletedItems(changes.deletedItems);

      if (repo.teams.isNotEmpty) {
        selectTeam(repo.teams.first.id); // id از int است
      }

      print('✅ Initial data loaded via fetchChanges. Sync token: ${repo.syncToken.value}');
      print(
        '📊 Stats - Teams: ${repo.teams.length}, Boards: ${repo.boardsMap.length}, '
        'Lists: ${repo.listsMap.length}, Cards: ${repo.cardsMap.length}, '
        'Card Members: ${repo.cardMembersMap.length}',
      );
    } catch (e) {
      print('Error loading initial data: $e');

      print('🔄 Trying fallback with indexWithBoards...');
      try {
        final response = await TeamService.indexWithBoards();
        repo.teams.value = response['teams'];
        for (var board in response['boards']) {
          _addOrUpdateBoard(board);
        }
        if (repo.teams.isNotEmpty) {
          selectTeam(repo.teams.first.id); // id از int است
        }
        print('✅ Fallback successful');
      } catch (fallbackError) {
        print('❌ Fallback also failed: $fallbackError');
      }
    }
  }

  // =============== TEAM METHODS ===============

  void selectTeam(int teamId) { // String → int
    final team = repo.teams.firstWhereOrNull((t) => t.id == teamId);
    if (team != null) {
      repo.currentTeam.value = team;
      print('✅ Team selected: ${team.name}');
      _loadTeamBoards(teamId); // String → int
    }
  }

  TeamModel? getTeamById(int teamId) { // String → int
    return repo.teams.firstWhereOrNull((team) => team.id == teamId);
  }

  Map<int, Map<String, dynamic>> getAllTeamsWithBoards() { // String → int
    return repo.getAllTeamsWithBoards();
  }

  Map<TeamModel, List<BoardModel>> getTeamsWithBoards() {
    return repo.getTeamsWithBoards();
  }

  List<TeamMemberModel> getTeamMembersByTeam(int teamId) { // String → int
    return repo.teamMembersByTeam[teamId] ?? [];
  }

  void addOrUpdateTeam(TeamModel team) {
    final index = repo.teams.indexWhere((t) => t.id == team.id);
    if (index != -1) {
      repo.teams[index] = team;
    } else {
      repo.teams.add(team);
    }
    repo.teamsMap[team.id] = team;
    repo.teams.refresh();
  }

  void removeTeam(int teamId) { // String → int
    repo.teams.removeWhere((t) => t.id == teamId);
    repo.teamsMap.remove(teamId);
    repo.teams.refresh();
  }

  // =============== BOARD METHODS ===============

  BoardModel? getBoardById(int boardId) { // String → int
    return repo.boardsMap[boardId];
  }

  Map<int, Map<String, dynamic>> getBoardListsWithCards(int boardId) { // String → int
    return repo.getBoardListsWithCards(boardId);
  }

  List<BoardModel> getTeamBoards(int teamId) { // String → int
    return repo.getTeamBoards(teamId);
  }

  List<BoardModel> getBoardsByTeam(int teamId) { // String → int
    return repo.getBoardsByTeam(teamId);
  }

  List<BoardModel> getArchivedBoardsByTeam(int teamId) { // String → int
    return repo.getArchivedBoardsByTeam(teamId);
  }

  // همه بردهای آرشیو شده کاربر در تمام تیم‌ها
  List<BoardModel> getAllArchivedBoards() {
    List<BoardModel> allArchivedBoards = [];
    
    // بررسی همه تیم‌های کاربر
    for (var team in repo.teams) {
      final archivedBoards = getArchivedBoardsByTeam(team.id);
      allArchivedBoards.addAll(archivedBoards);
    }
    
    return allArchivedBoards;
  }

  List<BoardMemberModel> getBoardMembersByBoard(int boardId) { // String → int
    return repo.boardMembersByBoard[boardId] ?? [];
  }

  void addOrUpdateBoard(BoardModel board) {
    _addOrUpdateBoard(board);
    repo.teams.refresh();
  }

  void deleteBoard(int boardId) { // String → int
    final board = repo.boardsMap[boardId];
    if (board != null) {
      final teamId = board.teamId;
      repo.boardsByTeam[teamId]?.removeWhere((b) => b.id == boardId);
      repo.boardsMap.remove(boardId);
      repo.teams.refresh();
      print('🗑️ برد حذف شد: $boardId');
    }
  }

  void optimisticUpdateBoardFields({
    required int boardId, // String → int
    String? title,
    String? visibility,
    bool? isStarred,
    BackgroundBoard? background,
  }) {
    final existingBoard = repo.boardsMap[boardId];
    if (existingBoard != null) {
      final updatedBoard = existingBoard.copyWith(
        title: title,
        visibility: visibility,
        isStarred: isStarred,
        background: background,
      );
      _addOrUpdateBoard(updatedBoard);
      print('🔄 UI updated optimistically for board: $boardId');
    }
  }

  // =============== LIST METHODS ===============

  Map<ListModel, List<CardModel>> getListsWithCards(int boardId) { // String → int
    return repo.getListsWithCards(boardId);
  }

  List<ListModel> getBoardLists(int boardId) { // String → int
    return repo.getBoardLists(boardId);
  }

  List<ListModel> getArchivedListsByBoard(int boardId) { // String → int
    return repo.getArchivedListsByBoard(boardId);
  }

  // =============== CARD METHODS ===============

  CardModel? getCardById(int cardId) { // String → int
    return repo.getCardById(cardId);
  }

  List<CardModel> getListCards(int listId) { // String → int
    return repo.getListCards(listId);
  }

  List<CardModel> getArchivedCardsByBoard(int boardId) { // String → int
    return repo.getArchivedCardsByBoard(boardId);
  }

  List<CardModel> getCardsByUserMember(int userId) { // String → int
    final List<CardModel> result = [];
    for (final cardMember in repo.cardMembersMap.values) {
      final card = repo.cardsMap[cardMember.cardId];
      if (card != null) {
        result.add(card);
      }
    }
    return result;
  }

  // =============== CARD OPTIMISTIC UPDATE METHODS ===============

  /// به‌روزرسانی اپتیمایز کارت (آفلاین)
  void optimisticUpdateCard(CardModel updatedCard) {
    final cardId = updatedCard.id; // .toString() حذف شد
    final oldCard = repo.cardsMap[cardId];
    
    if (oldCard == null) return;
    
    // به‌روزرسانی در cardsMap
    repo.cardsMap[cardId] = updatedCard;
    
    // اگر لیست کارت تغییر کرده باشد، از لیست قدیمی حذف و به لیست جدید اضافه کن
    final oldListId = oldCard.itemListId; // .toString() حذف شد
    final newListId = updatedCard.itemListId; // .toString() حذف شد
    
    if (oldListId != newListId) {
      // حذف از لیست قدیم
      if (repo.cardsByList.containsKey(oldListId)) {
        repo.cardsByList[oldListId]?.removeWhere((c) => c.id == updatedCard.id);
      }
      
      // اضافه به لیست جدید
      repo.cardsByList[newListId] ??= [];
      repo.cardsByList[newListId]!.removeWhere((c) => c.id == updatedCard.id);
      repo.cardsByList[newListId]!.add(updatedCard);
    } else {
      // اگر لیست تغییر نکرده، فقط کارت را در لیست فعلی به‌روز کن
      if (repo.cardsByList.containsKey(oldListId)) {
        final index = repo.cardsByList[oldListId]!
            .indexWhere((c) => c.id == updatedCard.id);
        if (index != -1) {
          repo.cardsByList[oldListId]![index] = updatedCard;
        }
      }
    }
    
    // برای رفرش کردن GetBuilderها
    update();
    print('🔄 Card updated optimistically: ${updatedCard.title}');
  }

  /// تغییر لیست کارت (برای درگ اند دراپ)
  void updateCardList(int cardId, int newListId) { // String → int
    final card = repo.cardsMap[cardId];
    if (card == null) return;
    
    final oldListId = card.itemListId;
    
    if (oldListId == newListId) return;
    
    // ایجاد نسخه به‌روزشده
    final updatedCard = card.copyWith(itemListId: newListId); // .toString() حذف شد
    
    // به‌روزرسانی در حافظه
    repo.cardsMap[cardId] = updatedCard;
    
    // حذف از لیست قدیم
    if (repo.cardsByList.containsKey(oldListId)) {
      repo.cardsByList[oldListId]?.removeWhere((c) => c.id == cardId);
    }
    
    // اضافه به لیست جدید
    repo.cardsByList[newListId] ??= [];
    if (!repo.cardsByList[newListId]!.any((c) => c.id == cardId)) {
      repo.cardsByList[newListId]!.add(updatedCard);
    }
    
    update();
    print('🔄 Card moved from list $oldListId to $newListId');
  }

  // =============== CARD MEMBER METHODS ===============

  List<CardMemberModel> getCardMembersByCard(int cardId) { // String → int
    return repo.cardMembersByCard[cardId] ?? [];
  }

  // =============== ACTIVITY METHODS ===============

  List<ActivityModel> getActivitiesByBoard(int boardId) { // String → int
    return repo.getActivitiesByBoard(boardId);
  }

  List<ActivityModel> getActivitiesByCard(int cardId) { // String → int
    return repo.getActivitiesByCard(cardId);
  }

  // =============== STATUS METHODS ===============

  int get currentSyncToken => repo.syncToken.value;

  // =============== POLLING ===============

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(Duration(seconds: totalPolling), (_) async {
      await _fetchChanges();
    });
    print('🔄 Polling started every 15 seconds');
  }

  Future<void> _fetchChanges() async {
    try {
      final changes = await PollingService.fetchChangesMainData(repo.syncToken.value);

      if (changes.hasChanges) {
        _processTeamChanges(changes);
        repo.syncToken.value = changes.syncToken;

        print('🔄 Changes applied. New sync token: ${changes.syncToken}');
        print(
          '📈 Updates - Teams: ${changes.teams.length}, '
          'Boards: ${changes.boards.length}, Lists: ${changes.lists.length}, '
          'Card Members: ${changes.cardMembers.length}',
        );
      }
    } catch (e) {
      print('Error fetching changes: $e');
    }
  }

  void _processTeamChanges(ChangesModel changes) {
    for (var team in changes.teams) {
      _addOrUpdateTeam(team);
    }

    for (var teamMember in changes.teamMembers) {
      addOrUpdateTeamMember(teamMember);
    }

    for (var board in changes.boards) {
      _addOrUpdateBoard(board);
    }

    for (var list in changes.lists) {
      addOrUpdateList(list);
    }

    for (var card in changes.cards) {
      _addOrUpdateCard(card);
    }

    for (var cardMember in changes.cardMembers) {
      addOrUpdateCardMember(cardMember);
    }

    for (var activity in changes.activities) {
      _addOrUpdateActivity(activity);
    }

    for (var boardMember in changes.boardMembers) {
      addOrUpdateBoardMember(boardMember);
    }

    _processDeletedItems(changes.deletedItems);
    repo.teams.refresh();
  }

  void _processDeletedItems(SimpleDeletedItems deletedItems) {
    if (deletedItems.isEmpty) return;
    print('🗑️ Processing deleted items: $deletedItems');

    for (var teamId in deletedItems.teams) {
      removeTeamWithChildren(teamId); // .toString() حذف شد
    }

    for (var boardId in deletedItems.boards) {
      removeBoardWithChildren(boardId); // .toString() حذف شد
    }

    for (var listId in deletedItems.lists) {
      removeListWithChildren(listId); // .toString() حذف شد
    }

    for (var cardId in deletedItems.cards) {
      removeCardWithChildren(cardId); // .toString() حذف شد
    }

    for (var teamMemberId in deletedItems.teamMembers) {
      removeTeamMember(teamMemberId); // .toString() حذف شد
    }

    for (var boardMemberId in deletedItems.boardMembers) {
      removeBoardMember(boardMemberId); // .toString() حذف شد
    }

    for (var cardMemberId in deletedItems.cardMembers) {
      removeCardMember(cardMemberId); // .toString() حذف شد
    }

    repo.teams.refresh();
  }

  // =============== PRIVATE HELPER METHODS ===============

  Future<void> _loadTeamBoards(int teamId) async { // String → int
    try {
      if (!repo.boardsByTeam.containsKey(teamId) ||
          repo.boardsByTeam[teamId]!.isEmpty) {
        print('📋 Loading boards for team: $teamId');
      }
    } catch (e) {
      print('Error loading team boards: $e');
    }
  }

  // =============== ADD/UPDATE METHODS ===============

  void _addOrUpdateTeam(TeamModel team) {
    final index = repo.teams.indexWhere((t) => t.id == team.id);
    if (index != -1) {
      repo.teams[index] = team;
    } else {
      repo.teams.add(team);
    }
    repo.teamsMap[team.id] = team;
  }

  void addOrUpdateTeamMember(TeamMemberModel teamMember) {
    repo.teamMembersMap[teamMember.id] = teamMember;
    final teamId = teamMember.teamid;
    repo.teamMembersByTeam[teamId] ??= [];
    final index = repo.teamMembersByTeam[teamId]!.indexWhere(
      (tm) => tm.id == teamMember.id,
    );
    if (index != -1) {
      repo.teamMembersByTeam[teamId]![index] = teamMember;
    } else {
      repo.teamMembersByTeam[teamId]!.add(teamMember);
    }
  }

  void _addOrUpdateBoard(BoardModel board) {
    final teamId = board.teamId;
    repo.boardsByTeam[teamId] ??= [];
    final index = repo.boardsByTeam[teamId]!.indexWhere(
      (b) => b.id == board.id,
    );
    if (index != -1) {
      repo.boardsByTeam[teamId]![index] = board;
    } else {
      repo.boardsByTeam[teamId]!.add(board);
    }
    repo.boardsMap[board.id] = board;
  }

  void addOrUpdateList(ListModel list) {
    repo.listsMap[list.id] = list;
    final boardId = list.boardId;
    repo.listsByBoard[boardId] ??= [];
    final index = repo.listsByBoard[boardId]!.indexWhere(
      (l) => l.id == list.id,
    );
    if (index != -1) {
      repo.listsByBoard[boardId]![index] = list;
    } else {
      repo.listsByBoard[boardId]!.add(list);
    }
    repo.listsByBoard.refresh();
  }

  void _addOrUpdateCard(CardModel card) {
    repo.cardsMap[card.id] = card;
    final listId = card.itemListId;
    repo.cardsByList[listId] ??= [];
    final index = repo.cardsByList[listId]!.indexWhere((c) => c.id == card.id);
    if (index != -1) {
      repo.cardsByList[listId]![index] = card;
    } else {
      repo.cardsByList[listId]!.add(card);
    }
  }

  void addOrUpdateCardMember(CardMemberModel cardMember) {
    repo.cardMembersMap[cardMember.id] = cardMember;
    final cardId = cardMember.cardId;
    repo.cardMembersByCard[cardId] ??= [];
    final index = repo.cardMembersByCard[cardId]!.indexWhere(
      (cm) => cm.id == cardMember.id,
    );
    if (index != -1) {
      repo.cardMembersByCard[cardId]![index] = cardMember;
    } else {
      repo.cardMembersByCard[cardId]!.add(cardMember);
    }
  }

  void _addOrUpdateActivity(ActivityModel activity) {
    repo.activitiesMap[activity.id] = activity;

    if (activity.cardId != 0) { // .isEmpty حذف شد برای int
      repo.activitiesByCard[activity.cardId] ??= [];
      final existingIndex = repo.activitiesByCard[activity.cardId]!.indexWhere(
        (a) => a.id == activity.id,
      );
      if (existingIndex == -1) {
        repo.activitiesByCard[activity.cardId]!.add(activity);
      } else {
        repo.activitiesByCard[activity.cardId]![existingIndex] = activity;
      }
    }

    if (activity.boardId != 0) { // .isEmpty حذف شد برای int
      repo.activitiesByBoard[activity.boardId] ??= [];
      final existingIndex = repo.activitiesByBoard[activity.boardId]!
          .indexWhere((a) => a.id == activity.id);
      if (existingIndex == -1) {
        repo.activitiesByBoard[activity.boardId]!.add(activity);
      } else {
        repo.activitiesByBoard[activity.boardId]![existingIndex] = activity;
      }
    }
  }

  void addOrUpdateBoardMember(BoardMemberModel boardMember) {
    repo.boardMembersMap[boardMember.id] = boardMember;
    final boardId = boardMember.boardId;
    repo.boardMembersByBoard[boardId] ??= [];
    final index = repo.boardMembersByBoard[boardId]!.indexWhere(
      (bm) => bm.id == boardMember.id,
    );
    if (index != -1) {
      repo.boardMembersByBoard[boardId]![index] = boardMember;
    } else {
      repo.boardMembersByBoard[boardId]!.add(boardMember);
    }
  }

  // =============== DELETE METHODS ===============

  void removeTeamMember(int teamMemberId) { // String → int
    repo.teamMembersMap.remove(teamMemberId);
    for (var entry in repo.teamMembersByTeam.entries) {
      entry.value.removeWhere((tm) => tm.id == teamMemberId);
    }
    print('🗑️ Team member deleted: $teamMemberId');
  }

  void removeBoardMember(int boardMemberId) { // String → int
    repo.boardMembersMap.remove(boardMemberId);
    for (var entry in repo.boardMembersByBoard.entries) {
      entry.value.removeWhere((bm) => bm.id == boardMemberId);
    }
    print('🗑️ Board member deleted: $boardMemberId');
  }

  void removeCardMember(int cardMemberId) { // String → int
    repo.cardMembersMap.remove(cardMemberId);
    for (var entry in repo.cardMembersByCard.entries) {
      entry.value.removeWhere((cm) => cm.id == cardMemberId);
    }
    print('🗑️ Card member deleted: $cardMemberId');
  }

  void removeTeamWithChildren(int teamId) { // String → int
    repo.teams.removeWhere((t) => t.id == teamId);
    repo.teamsMap.remove(teamId);

    final boards = repo.boardsByTeam[teamId] ?? [];
    for (var board in boards) {
      removeBoardWithChildren(board.id);
    }
    repo.boardsByTeam.remove(teamId);
    repo.teamMembersByTeam.remove(teamId);

    print('🗑️ Team deleted with all children: $teamId');
  }

  void removeBoardWithChildren(int boardId) { // String → int
    repo.boardsMap.remove(boardId);

    int? teamId;
    for (var entry in repo.boardsByTeam.entries) {
      if (entry.value.any((board) => board.id == boardId)) {
        teamId = entry.key;
        break;
      }
    }

    if (teamId != null) {
      repo.boardsByTeam[teamId]?.removeWhere((b) => b.id == boardId);
    }

    final lists = repo.listsByBoard[boardId] ?? [];
    for (var list in lists) {
      removeListWithChildren(list.id);
    }
    repo.listsByBoard.remove(boardId);
    repo.boardMembersByBoard.remove(boardId);
    repo.activitiesByBoard.remove(boardId);
    repo.removeAllCardMembersByBoard(boardId);

    print('🗑️ Board deleted with all children: $boardId');
  }

  void removeListWithChildren(int listId) { // String → int
    repo.listsMap.remove(listId);

    int? boardId;
    for (var entry in repo.listsByBoard.entries) {
      if (entry.value.any((list) => list.id == listId)) {
        boardId = entry.key;
        break;
      }
    }

    if (boardId != null) {
      repo.listsByBoard[boardId]?.removeWhere((l) => l.id == listId);
    }

    final cards = repo.cardsByList[listId] ?? [];
    for (var card in cards) {
      removeCardWithChildren(card.id);
    }
    repo.cardsByList.remove(listId);

    print('🗑️ List deleted with all children: $listId');
  }

  void removeCardWithChildren(int cardId) { // String → int
    repo.cardsMap.remove(cardId);

    int? listId;
    for (var entry in repo.cardsByList.entries) {
      if (entry.value.any((card) => card.id == cardId)) {
        listId = entry.key;
        break;
      }
    }

    if (listId != null) {
      repo.cardsByList[listId]?.removeWhere((c) => c.id == cardId);
    }

    repo.cardMembersByCard.remove(cardId);
    repo.activitiesByCard.remove(cardId);

    print('🗑️ Card deleted with all children: $cardId');
  }
}