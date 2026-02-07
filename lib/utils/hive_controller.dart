import 'package:flow/model/background_board.dart';
import 'package:flow/service/background_board_service.dart';
import 'package:hive_flutter/adapters.dart';

class HiveController {
  //variablies
static late Box<BackgroundBoard>_bg;
  static Future<void> init() async {
    await Hive.initFlutter();

    //register Adaptor
    Hive.registerAdapter(BackgroundBoardAdapter());

    //hive open box
     _bg= await Hive.openBox('bg');

    //handle hasData
    await BgBoardService.handleDate();
  }
}
