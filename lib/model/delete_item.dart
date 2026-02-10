class SimpleDeletedItems {
  final List<int> teams;
  final List<int> boards;
  final List<int> lists;
  final List<int> cards;
  final List<int> teamMembers;
  final List<int> boardMembers;
  final List<int> cardMembers;
  final List<int> activities;

  SimpleDeletedItems({
    this.teams = const [],
    this.boards = const [],
    this.lists = const [],
    this.cards = const [],
    this.teamMembers = const [],
    this.boardMembers = const [],
    this.cardMembers = const [],
    this.activities = const [],
  });

  factory SimpleDeletedItems.fromJson(Map<String, dynamic> json) {
    return SimpleDeletedItems(
      teams: _parseIntList(json['teams']),
      boards: _parseIntList(json['boards']),
      lists: _parseIntList(json['item_lists']),
      cards: _parseIntList(json['cards']),
      teamMembers: _parseIntList(json['team_members']),
      boardMembers: _parseIntList(json['board_members']),
      cardMembers: _parseCardMemberIds(json['card_members']),
      activities: _parseCardMemberIds(json['activities']),
    );
  }

  static List<int> _parseIntList(dynamic data) {
    if (data is List) {
      return data.whereType<int>().toList();
    }
    return [];
  }

  static List<int> _parseCardMemberIds(dynamic data) {
    if (data is List) {
      final List<int> ids = [];
      for (var item in data) {
        if (item is int) {
          ids.add(item);
        } else if (item is Map<String, dynamic> && item.containsKey('id')) {
          final id = item['id'];
          if (id is int) {
            ids.add(id);
          } else if (id is String) {
            ids.add(int.tryParse(id) ?? 0);
          }
        }
      }
      return ids;
    }
    return [];
  }

  bool get isEmpty =>
      teams.isEmpty &&
      boards.isEmpty &&
      lists.isEmpty &&
      cards.isEmpty &&
      activities.isEmpty &&
      teamMembers.isEmpty &&
      boardMembers.isEmpty &&
      cardMembers.isEmpty;

  bool get isNotEmpty => !isEmpty;

  @override
  String toString() {
    return 'SimpleDeletedItems(teams: $teams, boards: $boards, lists: $lists, cards: $cards, '
        'teamMembers: $teamMembers, boardMembers: $boardMembers, cardMembers: $cardMembers)';
  }
}
