

import 'package:flow/model/activities.dart';
import 'package:flow/model/board.dart';
import 'package:flow/model/board_member.dart';
import 'package:flow/model/card.dart';
import 'package:flow/model/card_member.dart';
import 'package:flow/model/delete_item.dart';
import 'package:flow/model/list.dart';
import 'package:flow/model/team.dart';
import 'package:flow/model/team_members.dart';

class ChangesModel {
  final List<TeamModel> teams;
  final List<TeamMemberModel> teamMembers;
  final List<BoardModel> boards;
  final List<ListModel> lists;
  final List<CardModel> cards;
  final List<CardMemberModel> cardMembers;
  final List<ActivityModel> activities;
  final List<BoardMemberModel> boardMembers;
  final SimpleDeletedItems deletedItems; // تغییر کرد
  final int syncToken;
  final DateTime timestamp;

  ChangesModel({
    required this.teams,
    required this.teamMembers,
    required this.boards,
    required this.lists,
    required this.cards,
    required this.cardMembers,
    required this.activities,
    required this.boardMembers,
    required this.deletedItems, // تغییر کرد
    required this.syncToken,
    required this.timestamp,
  });

  factory ChangesModel.fromJson(Map<String, dynamic> json) {
    return ChangesModel(
      teams: (json['teams'] as List? ?? []).map((t) => TeamModel.fromJson(t)).toList(),
      teamMembers: (json['team_members'] as List? ?? []).map((tm) => TeamMemberModel.fromJson(tm)).toList(),
      boards: (json['boards'] as List? ?? []).map((b) => BoardModel.fromJson(b)).toList(),
      lists: (json['lists'] as List? ?? []).map((l) => ListModel.fromJson(l)).toList(),
      cards: (json['cards'] as List? ?? []).map((c) => CardModel.fromJson(c)).toList(),
      cardMembers: (json['card_members'] as List? ?? []).map((cm) => CardMemberModel.fromJson(cm)).toList(),
      activities: (json['activities'] as List? ?? []).map((a) => ActivityModel.fromJson(a)).toList(),
      boardMembers: (json['board_members'] as List? ?? []).map((bm) => BoardMemberModel.fromJson(bm)).toList(),
      deletedItems: SimpleDeletedItems.fromJson(json['deleted_items'] ?? {}), // تغییر کرد
      syncToken: json['sync_token'] ?? 0,
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
    );
  }

  bool get hasChanges => 
      teams.isNotEmpty || 
      teamMembers.isNotEmpty || 
      boards.isNotEmpty || 
      lists.isNotEmpty || 
      cards.isNotEmpty || 
      cardMembers.isNotEmpty ||
      activities.isNotEmpty || 
      boardMembers.isNotEmpty ||
      deletedItems.isNotEmpty; // تغییر کرد
}