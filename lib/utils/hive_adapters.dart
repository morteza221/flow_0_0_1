import 'package:flow/model/activities.dart';
import 'package:flow/model/background_board.dart';
import 'package:flow/model/board.dart';
import 'package:flow/model/board_member.dart';
import 'package:flow/model/card.dart';
import 'package:flow/model/card_member.dart';
import 'package:flow/model/list.dart';
import 'package:flow/model/message.dart';
import 'package:flow/model/team.dart';
import 'package:flow/model/team_members.dart';
import 'package:hive/hive.dart';
//
class HiveAdapters {
  static void register() {
  if (!Hive.isAdapterRegistered(0))  Hive.registerAdapter(BackgroundBoardAdapter());
  if (!Hive.isAdapterRegistered(1))  Hive.registerAdapter(TeamModelAdapter());
  if (!Hive.isAdapterRegistered(2))  Hive.registerAdapter(TeamMemberModelAdapter());
  if (!Hive.isAdapterRegistered(3))  Hive.registerAdapter(BoardModelAdapter());
  if (!Hive.isAdapterRegistered(4))  Hive.registerAdapter(BoardMemberModelAdapter());
  if (!Hive.isAdapterRegistered(5))  Hive.registerAdapter(ListModelAdapter());
  if (!Hive.isAdapterRegistered(6))  Hive.registerAdapter(CardModelAdapter());
  if (!Hive.isAdapterRegistered(7))  Hive.registerAdapter(CardMemberModelAdapter());
  if (!Hive.isAdapterRegistered(8))  Hive.registerAdapter(ActivityModelAdapter());
  if (!Hive.isAdapterRegistered(9))  Hive.registerAdapter(MessageModelAdapter());
  }
}
