// import 'package:hive/hive.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:flow/model/background_board.dart';

// class HiveHelper {
//   static const String _boxName = 'backgrounds';
//   static bool _isInitialized = false;

//   static Future<void> init() async {
//     if (_isInitialized) return;
    
//     // فقط برای موبایل
//     final appDir = await getApplicationDocumentsDirectory();
//     Hive.init(appDir.path);
    
//     if (!Hive.isAdapterRegistered(10)) {
//       Hive.registerAdapter(BackgroundBoardAdapter());
//     }
    
//     await Hive.openBox<BackgroundBoard>(_boxName);
//     _isInitialized = true;
//     print('✅ Hive initialized');
//   }

//   static Future<void> saveBackgrounds(List<BackgroundBoard> backgrounds) async {
//     final box = Hive.box<BackgroundBoard>(_boxName);
//     await box.clear();
    
//     // ذخیره همه
//     for (var bg in backgrounds) {
//       await box.put(bg.id, bg);
//     }
    
//     print('✅ Saved ${backgrounds.length} backgrounds to Hive');
//   }

//   static Future<List<BackgroundBoard>> getBackgrounds() async {
//     final box = Hive.box<BackgroundBoard>(_boxName);
//     return box.values.toList();
//   }

//   static Future<bool> hasBackgrounds() async {
//     final box = Hive.box<BackgroundBoard>(_boxName);
//     return box.isNotEmpty;
//   }
// }