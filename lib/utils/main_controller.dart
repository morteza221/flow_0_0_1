// lib/presentation/controllers/main_controller.dart
import 'dart:async';
import 'package:flow/model/activities.dart';
import 'package:flow/model/board_member.dart';
import 'package:flow/model/card_member.dart';
import 'package:flow/model/changes.dart';
import 'package:flow/model/delete_item.dart';
import 'package:flow/model/team_members.dart';
import 'package:flow/utils/hive_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:flow/service/polling.dart';
import 'package:flow/service/team.dart';
import 'package:flow/model/team.dart';
import 'package:flow/model/board.dart';
import 'package:flow/model/list.dart';
import 'package:flow/model/card.dart';

class MainController extends GetxController {
  // Singleton instance
  static MainController get instance => Get.find<MainController>();
  
  final hive = HiveController.instance;
  Timer? _pollTimer;

  // Observable State
  final RxList<TeamModel> teams = <TeamModel>[].obs;
  final RxList<BoardModel> allBoards = <BoardModel>[].obs;
  final RxList<ListModel> allLists = <ListModel>[].obs;
  final RxList<CardModel> allCards = <CardModel>[].obs;
  final RxList<TeamMemberModel> allTeamMembers = <TeamMemberModel>[].obs;
  final RxList<BoardMemberModel> allBoardMembers = <BoardMemberModel>[].obs;
  final RxList<CardMemberModel> allCardMembers = <CardMemberModel>[].obs;
  final RxList<ActivityModel> allActivities = <ActivityModel>[].obs;
  
  final Rx<TeamModel?> currentTeam = Rx<TeamModel?>(null);
  final RxInt syncToken = 0.obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() async {
    super.onInit();
    await _initializeApp();
  }

  // ==================== INITIALIZATION ====================
  Future<void> _initializeApp() async {
    isLoading.value = true;
    hasError.value = false;

    try {
      // 1. Initialize Hive
      await hive.init();

      // 2. Check if we have cached data
      if (hive.hasData()) {
        await _loadFromCache();
      } else {
        await _loadFromServer();
      }

      // 3. Start polling for updates
      _startPolling();

      // 4. Listen to Hive changes
      _setupHiveListeners();

      print('🚀 App initialized successfully');
    } catch (e) {
      hasError.value = true;
      errorMessage.value = 'Failed to initialize app: $e';
      print('❌ App initialization error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ==================== CACHE METHODS ====================
  Future<void> _loadFromCache() async {
    print('📂 Loading data from cache...');

    // Load all data
    teams.value = hive.getAllTeams();
    allBoards.value = hive.getAllBoards();
    allLists.value = hive.getAllLists();
    allCards.value = hive.getAllCards();
    allTeamMembers.value = hive.getAllTeamMembers();
    allBoardMembers.value = hive.getAllBoardMembers();
    allCardMembers.value = hive.getAllCardMembers();
    allActivities.value = hive.getAllActivities();

    // Load sync token
    syncToken.value = hive.getSyncToken();

    // Load current team from settings
    final cachedTeamId = hive.getCurrentTeam();
    if (cachedTeamId != null) {
      final team = hive.getTeamById(cachedTeamId);
      if (team != null) {
        currentTeam.value = team;
      }
    }

    // If no current team, select first one
    if (currentTeam.value == null && teams.isNotEmpty) {
      selectTeam(teams.first.id);
    }

    print('''
    ✅ Cache loaded:
      Teams: ${teams.length}
      Boards: ${allBoards.length}
      Lists: ${allLists.length}
      Cards: ${allCards.length}
      Team Members: ${allTeamMembers.length}
      Board Members: ${allBoardMembers.length}
      Card Members: ${allCardMembers.length}
      Activities: ${allActivities.length}
      Sync Token: $syncToken
    ''');
  }

  // ==================== SERVER METHODS ====================
  Future<void> _loadFromServer() async {
    print('🌐 Loading data from server...');

    try {
      // Try main endpoint
      final changes = await PollingService.fetchChangesMainData(0);
      await _processChanges(changes);
    } catch (e) {
      print('⚠️ Main endpoint failed: $e');
      await _tryFallbackEndpoint();
    }
  }

  Future<void> _processChanges(ChangesModel changes) async {
    print('🔄 Processing changes...');
    print('''
    📊 Changes received:
      Teams: ${changes.teams.length}
      Boards: ${changes.boards.length}
      Lists: ${changes.lists.length}
      Cards: ${changes.cards.length}
      Team Members: ${changes.teamMembers.length}
      Board Members: ${changes.boardMembers.length}
      Card Members: ${changes.cardMembers.length}
      Activities: ${changes.activities.length}
      Sync Token: ${changes.syncToken}
    ''');

    // Save teams
    if (changes.teams.isNotEmpty) {
      print('💾 Saving ${changes.teams.length} teams...');
      await hive.saveTeams(changes.teams);
      teams.value = changes.teams;
    }

    // Save boards
    if (changes.boards.isNotEmpty) {
      print('💾 Saving ${changes.boards.length} boards...');
      await hive.saveBoards(changes.boards);
      allBoards.value = changes.boards;
    }

    // Save lists
    if (changes.lists.isNotEmpty) {
      print('💾 Saving ${changes.lists.length} lists...');
      await hive.saveLists(changes.lists);
      allLists.value = changes.lists;
    }

    // Save cards
    if (changes.cards.isNotEmpty) {
      print('💾 Saving ${changes.cards.length} cards...');
      await hive.saveCards(changes.cards);
      allCards.value = changes.cards;
    }

    // Save team members
    if (changes.teamMembers.isNotEmpty) {
      print('💾 Saving ${changes.teamMembers.length} team members...');
      await hive.saveTeamMembers(changes.teamMembers);
      allTeamMembers.value = changes.teamMembers;
    }

    // Save board members
    if (changes.boardMembers.isNotEmpty) {
      print('💾 Saving ${changes.boardMembers.length} board members...');
      await hive.saveBoardMembers(changes.boardMembers);
      allBoardMembers.value = changes.boardMembers;
    }

    // Save card members
    if (changes.cardMembers.isNotEmpty) {
      print('💾 Saving ${changes.cardMembers.length} card members...');
      await hive.saveCardMembers(changes.cardMembers);
      allCardMembers.value = changes.cardMembers;
    }

    // Save activities
    if (changes.activities.isNotEmpty) {
      print('💾 Saving ${changes.activities.length} activities...');
      await hive.saveActivities(changes.activities);
      allActivities.value = changes.activities;
    }

    // Process deleted items
    if (changes.deletedItems.isNotEmpty) {
      // print('🗑️ Processing ${changes.deletedItems.totalCount} deleted items...');
      await _processDeletedItems(changes.deletedItems);
    }

    // Update sync token
    if (changes.syncToken > 0) {
      await hive.setSyncToken(changes.syncToken);
      syncToken.value = changes.syncToken;
      print('🔑 Sync token updated: ${changes.syncToken}');
    }

    // Select first team if none selected
    if (teams.isNotEmpty && currentTeam.value == null) {
      selectTeam(teams.first.id);
    }

    // نمایش آمار نهایی
    _printStats();
  }

  Future<void> _processDeletedItems(SimpleDeletedItems deletedItems) async {
    // حذف تیم‌ها
    for (var teamId in deletedItems.teams) {
      await hive.deleteTeam(teamId);
    }
    
    // حذف بردها
    for (var boardId in deletedItems.boards) {
      await hive.deleteBoard(boardId);
    }
    
    // حذف لیست‌ها
    for (var listId in deletedItems.lists) {
      await hive.deleteList(listId);
    }
    
    // حذف کارت‌ها
    for (var cardId in deletedItems.cards) {
      await hive.deleteCard(cardId);
    }
    
    // حذف اعضای تیم
    for (var memberId in deletedItems.teamMembers) {
      await hive.deleteTeamMember(memberId);
    }
    
    // حذف اعضای برد
    for (var memberId in deletedItems.boardMembers) {
      await hive.deleteBoardMember(memberId);
    }
    
    // حذف اعضای کارت
    for (var memberId in deletedItems.cardMembers) {
      await hive.deleteCardMember(memberId);
    }
    
    // حذف فعالیت‌ها
    for (var activityId in deletedItems.activities) {
      await hive.deleteActivity(activityId);
    }
    
    // print('✅ Deleted ${deletedItems.totalCount} items');
    
    // بروزرسانی لیست‌ها بعد از حذف
    teams.value = hive.getAllTeams();
    allBoards.value = hive.getAllBoards();
    allLists.value = hive.getAllLists();
    allCards.value = hive.getAllCards();
    allTeamMembers.value = hive.getAllTeamMembers();
    allBoardMembers.value = hive.getAllBoardMembers();
    allCardMembers.value = hive.getAllCardMembers();
    allActivities.value = hive.getAllActivities();
  }

  void _printStats() {
    print('''
    📊 Current Hive stats:
      Teams: ${teams.length}
      Boards: ${allBoards.length}
      Lists: ${allLists.length}
      Cards: ${allCards.length}
      Team Members: ${allTeamMembers.length}
      Board Members: ${allBoardMembers.length}
      Card Members: ${allCardMembers.length}
      Activities: ${allActivities.length}
    ''');
  }

  Future<void> _tryFallbackEndpoint() async {
    try {
      final response = await TeamService.indexWithBoards();

      if (response['teams'] != null && response['teams'].isNotEmpty) {
        final teamsList = (response['teams'] as List)
            .map((t) => TeamModel.fromJson(t)).toList();
        await hive.saveTeams(teamsList);
        teams.value = teamsList;
      }

      if (response['boards'] != null && response['boards'].isNotEmpty) {
        final boardsList = (response['boards'] as List)
            .map((b) => BoardModel.fromJson(b)).toList();
        await hive.saveBoards(boardsList);
        allBoards.value = boardsList;
      }

      if (teams.isNotEmpty) {
        selectTeam(teams.first.id);
      }

      print('🔄 Fallback data loaded successfully');
    } catch (e) {
      print('❌ All data sources failed: $e');
      hasError.value = true;
      errorMessage.value = 'Cannot load data. Please check your connection.';
    }
  }

  // ==================== TEAM METHODS ====================
  void selectTeam(int teamId) {
    final team = teams.firstWhereOrNull((t) => t.id == teamId);
    if (team != null) {
      currentTeam.value = team;
      hive.setCurrentTeam(teamId);
      print('✅ Team selected: ${team.name} (ID: $teamId)');
      update();
    }
  }

  TeamModel? getTeamById(int teamId) {
    return teams.firstWhereOrNull((team) => team.id == teamId);
  }

  void addOrUpdateTeam(TeamModel team) {
    final index = teams.indexWhere((t) => t.id == team.id);
    if (index >= 0) {
      teams[index] = team;
    } else {
      teams.add(team);
    }
    teams.refresh();
    hive.saveTeam(team);
    update();
  }

  // ==================== BOARD METHODS ====================
  List<BoardModel> getBoardsByTeam(int teamId) {
    return allBoards.where((board) => board.teamId == teamId).toList();
  }

  BoardModel? getBoardById(int boardId) {
    return allBoards.firstWhereOrNull((board) => board.id == boardId);
  }

  List<BoardModel> getAllStarredBoards() {
    return allBoards.where((board) => board.isStarred == true).toList();
  }

  List<BoardModel> getArchivedBoardsByTeam(int teamId) {
    return getBoardsByTeam(teamId)
        .where((board) => board.deletedAt != null)
        .toList();
  }

  List<BoardModel> getAllArchivedBoards() {
    return allBoards.where((board) => board.deletedAt != null).toList();
  }

  Map<TeamModel, List<BoardModel>> getTeamsWithBoards() {
    final result = <TeamModel, List<BoardModel>>{};
    for (var team in teams) {
      result[team] = getBoardsByTeam(team.id);
    }
    return result;
  }

  // ==================== LIST METHODS ====================
  List<ListModel> getListsByBoard(int boardId) {
    return allLists.where((list) => list.boardId == boardId).toList();
  }

  List<ListModel> getArchivedListsByBoard(int boardId) {
    return getListsByBoard(boardId)
        .where((list) => list.deletedAt != null)
        .toList();
  }

  Map<ListModel, List<CardModel>> getListsWithCards(int boardId) {
    final result = <ListModel, List<CardModel>>{};
    final lists = getListsByBoard(boardId);

    for (var list in lists) {
      final cards = getCardsByList(list.id);
      result[list] = cards;
    }

    return result;
  }

  // ==================== CARD METHODS ====================
  CardModel? getCardById(int cardId) {
    return allCards.firstWhereOrNull((card) => card.id == cardId);
  }

  List<CardModel> getCardsByList(int listId) {
    return allCards.where((card) => card.itemListId == listId).toList();
  }

  List<CardModel> getArchivedCardsByBoard(int boardId) {
    final lists = getListsByBoard(boardId);
    final listIds = lists.map((list) => list.id).toSet();

    return allCards
        .where(
          (card) => listIds.contains(card.itemListId) && card.deletedAt != null,
        )
        .toList();
  }

  Future<void> optimisticUpdateCard(CardModel card) async {
    final oldCard = getCardById(card.id);

    // Check if list changed
    if (oldCard != null && oldCard.itemListId != card.itemListId) {
      print(
        '🔄 Card moved from list ${oldCard.itemListId} to ${card.itemListId}',
      );
    }

    await hive.saveCard(card);
    final index = allCards.indexWhere((c) => c.id == card.id);
    if (index >= 0) {
      allCards[index] = card;
    } else {
      allCards.add(card);
    }
    allCards.refresh();
    update();
    print('✅ Card updated: ${card.title}');
  }

  void updateCardList(int cardId, int newListId) {
    final card = getCardById(cardId);
    if (card == null) return;

    final updatedCard = card.copyWith(itemListId: newListId);
    optimisticUpdateCard(updatedCard);
  }

  // ==================== TEAM MEMBER METHODS ====================
  List<TeamMemberModel> getTeamMembersByTeam(int teamId) {
    return allTeamMembers.where((member) => member.teamid == teamId).toList();
  }

  // ==================== BOARD MEMBER METHODS ====================
  BoardMemberModel? getBoardMemberById(int memberId) {
    return allBoardMembers.firstWhereOrNull((member) => member.id == memberId);
  }

  List<BoardMemberModel> getBoardMembersByBoard(int boardId) {
    return allBoardMembers.where((member) => member.boardId == boardId).toList();
  }

  List<BoardMemberModel> getBoardMembersByUser(int userId) {
    return allBoardMembers.where((member) => member.userId == userId).toList();
  }

  bool isUserInBoard(int boardId, int userId) {
    return getBoardMembersByBoard(boardId)
        .any((member) => member.userId == userId);
  }

  // ==================== CARD MEMBER METHODS ====================
  List<CardMemberModel> getCardMembersByCard(int cardId) {
    return allCardMembers.where((member) => member.cardId == cardId).toList();
  }

  // ==================== ACTIVITY METHODS ====================
  List<ActivityModel> getActivitiesByBoard(int boardId) {
    return allActivities.where((activity) => activity.boardId == boardId).toList();
  }

  List<ActivityModel> getActivitiesByCard(int cardId) {
    return allActivities.where((activity) => activity.cardId == cardId).toList();
  }

  // ==================== POLLING & SYNC ====================
  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 15), (_) async {
      if (!isLoading.value) {
        await _fetchChanges();
      }
    });
    print('🔄 Polling started (15s interval)');
  }

  Future<void> _fetchChanges() async {
    try {
      final changes = await PollingService.fetchChangesMainData(syncToken.value);
      
      if (changes.hasChanges) {
        await _processChanges(changes);
        print('✅ Polling changes applied');
      } else {
        print('📭 No changes in polling');
      }
    } catch (e) {
      print('⚠️ Polling error: $e');
    }
  }

  void stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
    print('🛑 Polling stopped');
  }

  // ==================== LISTENERS ====================
  void _setupHiveListeners() {
    hive.watchTeams().listen((hiveTeams) {
      if (!listEquals(teams, hiveTeams)) {
        teams.value = hiveTeams;
      }
    });

    hive.watchBoards().listen((hiveBoards) {
      if (!listEquals(allBoards, hiveBoards)) {
        allBoards.value = hiveBoards;
      }
    });

    hive.watchLists().listen((hiveLists) {
      if (!listEquals(allLists, hiveLists)) {
        allLists.value = hiveLists;
      }
    });

    hive.watchCards().listen((hiveCards) {
      if (!listEquals(allCards, hiveCards)) {
        allCards.value = hiveCards;
      }
    });
    
    update();
  }

  // ==================== UTILITY METHODS ====================
  Future<void> refreshData() async {
    isLoading.value = true;
    hasError.value = false;
    
    try {
      print('🔄 Manual refresh started...');
      await _loadFromServer();
      print('✅ Refresh completed successfully');
    } catch (e) {
      print('❌ Refresh failed: $e');
      hasError.value = true;
      errorMessage.value = 'Failed to refresh data: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void clearCache() async {
    await hive.clearAll();
    teams.value = [];
    allBoards.value = [];
    allLists.value = [];
    allCards.value = [];
    allTeamMembers.value = [];
    allBoardMembers.value = [];
    allCardMembers.value = [];
    allActivities.value = [];
    currentTeam.value = null;
    syncToken.value = 0;
    print('🧹 Cache cleared');
    update();
  }

  Map<String, int> getStats() {
    return {
      'teams': teams.length,
      'boards': allBoards.length,
      'lists': allLists.length,
      'cards': allCards.length,
      'team_members': allTeamMembers.length,
      'board_members': allBoardMembers.length,
      'card_members': allCardMembers.length,
      'activities': allActivities.length,
    };
  }

  // ==================== CLEANUP ====================
  @override
  void onClose() {
    stopPolling();
    hive.close();
    print('🔴 MainController disposed');
    super.onClose();
  }
}