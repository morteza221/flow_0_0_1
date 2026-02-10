// // lib/domain/repositories/main_repository.dart
// import 'package:flow/utils/hive_controller.dart';
// import 'package:get/get.dart';
// import 'package:flow/model/team.dart';
// import 'package:flow/model/board.dart';
// import 'package:flow/model/list.dart';
// import 'package:flow/model/card.dart';

// class MainRepository {
//   // Observable streams from Hive
//   final RxList<TeamModel> teams = <TeamModel>[].obs;
//   final RxMap<int, TeamModel> teamsMap = <int, TeamModel>{}.obs;
//   final RxMap<int, List<BoardModel>> boardsByTeam = <int, List<BoardModel>>{}.obs;
//   final RxMap<int, BoardModel> boardsMap = <int, BoardModel>{}.obs;
//   final RxMap<int, List<ListModel>> listsByBoard = <int, List<ListModel>>{}.obs;
//   final RxMap<int, List<CardModel>> cardsByList = <int, List<CardModel>>{}.obs;

//   final Rx<TeamModel?> currentTeam = Rx<TeamModel?>(null);
//   final RxInt syncToken = 0.obs;

//   // Constructor
//   MainRepository() {
//     _init();
//   }

//   Future<void> _init() async {
//     // Initialize Hive
//     await HiveController.init();
    
//     // Load initial data from Hive
//     _loadFromHive();
    
//     // Set up watchers
//     _setupWatchers();
//   }

//   void _loadFromHive() {
//     // Load teams
//     final hiveTeams = HiveController.getTeams();
//     teams.value = hiveTeams;
//     teamsMap.value = {for (var team in hiveTeams) team.id: team};

//     // Load sync token
//     syncToken.value = HiveController.getSyncToken();

//     // Rebuild relations
//     _rebuildRelations();
//   }

//   void _setupWatchers() {
//     // Watch for changes in Hive
//     HiveController.watchTeams().listen((hiveTeams) {
//       teams.value = hiveTeams;
//       teamsMap.value = {for (var team in hiveTeams) team.id: team};
//       _rebuildRelations();
//     });

//     HiveController.watchBoards().listen((hiveBoards) {
//       boardsMap.value = {for (var board in hiveBoards) board.id: board};
//       _rebuildBoardRelations();
//     });
//   }

//   void _rebuildRelations() {
//     // Rebuild boardsByTeam
//     final allBoards = HiveController.getBoards();
//     final newBoardsByTeam = <int, List<BoardModel>>{};
    
//     for (var board in allBoards) {
//       newBoardsByTeam[board.teamId] ??= [];
//       newBoardsByTeam[board.teamId]!.add(board);
//     }
    
//     boardsByTeam.value = newBoardsByTeam;

//     // Rebuild listsByBoard
//     final allLists = HiveController.getLists();
//     final newListsByBoard = <int, List<ListModel>>{};
    
//     for (var list in allLists) {
//       newListsByBoard[list.boardId] ??= [];
//       newListsByBoard[list.boardId]!.add(list);
//     }
    
//     listsByBoard.value = newListsByBoard;

//     // Rebuild cardsByList
//     final allCards = HiveController.getCards();
//     final newCardsByList = <int, List<CardModel>>{};
    
//     for (var card in allCards) {
//       newCardsByList[card.itemListId] ??= [];
//       newCardsByList[card.itemListId]!.add(card);
//     }
    
//     cardsByList.value = newCardsByList;
//   }

//   void _rebuildBoardRelations() {
//     // Logic for rebuilding board-specific relations
//   }

//   // ==================== Public Methods ====================

//   // تیم‌ها
//   Future<void> saveTeams(List<TeamModel> teamsList) async {
//     await HiveController.saveTeams(teamsList);
//   }

//   List<TeamModel> getTeams() => teams;

//   TeamModel? getTeamById(int teamId) => teamsMap[teamId];

//   void selectTeam(int teamId) {
//     currentTeam.value = teamsMap[teamId];
//   }

//   // بردها
//   Future<void> saveBoards(List<BoardModel> boardsList) async {
//     await HiveController.saveBoards(boardsList);
//   }

//   List<BoardModel> getBoardsByTeam(int teamId) {
//     return boardsByTeam[teamId] ?? [];
//   }

//   BoardModel? getBoardById(int boardId) => boardsMap[boardId];

//   // لیست‌ها
//   List<ListModel> getListsByBoard(int boardId) {
//     return listsByBoard[boardId] ?? [];
//   }

//   // کارت‌ها
//   List<CardModel> getCardsByList(int listId) {
//     return cardsByList[listId] ?? [];
//   }

//   CardModel? getCardById(int cardId) {
//     return HiveController.getCardById(cardId);
//   }

//   // Sync Token
//   Future<void> updateSyncToken(int token) async {
//     syncToken.value = token;
//     await HiveController.setSyncToken(token);
//   }

//   // داده‌های ترکیبی
//   Map<TeamModel, List<BoardModel>> getTeamsWithBoards() {
//     final result = <TeamModel, List<BoardModel>>{};
//     for (final team in teams) {
//       result[team] = getBoardsByTeam(team.id);
//     }
//     return result;
//   }

//   Map<ListModel, List<CardModel>> getListsWithCards(int boardId) {
//     final result = <ListModel, List<CardModel>>{};
//     final lists = getListsByBoard(boardId);
    
//     for (final list in lists) {
//       result[list] = getCardsByList(list.id);
//     }
    
//     return result;
//   }

//   // آرشیو
//   List<BoardModel> getArchivedBoardsByTeam(int teamId) {
//     return getBoardsByTeam(teamId)
//         .where((board) => board.deletedAt != null)
//         .toList();
//   }

//   // به‌روزرسانی اپتیمایزتیک
//   Future<void> optimisticUpdateCard(CardModel card) async {
//     // ذخیره در Hive
//     await HiveController.cardsBox.put(card.id, card);
    
//     // به‌روزرسانی روابط
//     final listId = card.itemListId;
//     final currentCards = cardsByList[listId] ?? [];
//     final index = currentCards.indexWhere((c) => c.id == card.id);
    
//     if (index != -1) {
//       currentCards[index] = card;
//     } else {
//       currentCards.add(card);
//     }
    
//     cardsByList[listId] = currentCards;
//     cardsByList.refresh();
//   }

//   // حذف
//   Future<void> deleteBoard(int boardId) async {
//     await HiveController.deleteBoard(boardId);
//     // Hive watcher به صورت خودکار UI را به‌روز می‌کند
//   }
// }