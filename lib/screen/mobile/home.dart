import 'package:flow/utils/main_controller.dart';
import 'package:flow/utils/singelton/board_observer.dart';
import 'package:flow/widget/menus/team_and_home_screen/manager_menu.dart';
import 'package:flow/utils/width_a_height_context.dart';
import 'package:flow/widget/common/app_header.dart';
import 'package:flow/widget/common/scrollbar_side.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/home_screen/starred_boards_ui.dart';
import 'package:flow/widget/home_screen/team_ui.dart';
import 'package:flow/config.dart';
import 'package:flow/model/board.dart';
import 'package:flow/model/team.dart';
import 'package:flow/widget/common/circle_loading.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart'; // اضافه کردن GetX

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int showMenu = 0;
  int mainDevshow = 0;
  TeamModel? teamSelected;
  int refreshKey = 0;
  int starredRefreshKey = 0;
  bool isLoading = true;

  final MainController mainController = Get.find<MainController>();
  Worker? _teamsWorker;

  @override
  void initState() {
    super.initState();

    // تنظیم callback برای تغییرات ستاره‌دار
    BoardsObserver().setStarCallback(() {
      if (mounted) {
        setState(() {
          refreshKey++;
          starredRefreshKey++;
        });
      }
    });

    // راه‌اندازی گوش‌دهنده به تغییرات تیم‌ها
    _setupTeamListener();

    // بارگذاری اولیه تیم‌ها
    _loadTeams();
  }

  void _setupTeamListener() {
    // فقط یک گوش‌دهنده ایجاد کن
    _teamsWorker = ever(mainController.repo.teams, (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  Future<void> _loadTeams() async {
    try {
      // اگر داده‌ها خالی هستند، بارگذاری کن
      if (mainController.repo.teams.isEmpty) {
        await mainController.loadInitialData();
      }
    } catch (e) {
      print('Error loading teams: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    // حذف گوش‌دهنده برای جلوگیری از memory leak
    _teamsWorker?.dispose();
    _teamsWorker = null;

    // تمیزکاری سایر listeners اگر وجود دارد
    // BoardsObserver().clearStarCallback();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = widthContext(context);
    double screenHeight = heightContext(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,

      body: isLoading
          ? Center(child: MLoading())
          : Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    AppHeader(
                      screenWidth: screenWidth,
                      onChangedMenu: (p0) => setState(() {
                        showMenu = p0;
                      }),
                    ),
                    Expanded(child: _buildMainDev(screenWidth)),
                  ],
                ),
                Positioned.fill(
                  child: ManagerMenu(
                    teamSelected: teamSelected,
                    showMenu: showMenu,
                    screenWidth: screenWidth,
                    screenHeight: screenHeight,
                    // ✅ تغییر این خط
                    teams: mainController.repo.teams,
                    onMenuChanged: (value) => setState(() {
                      showMenu = value;
                    }),
                    onThemeChanged: (p) => setState(() {}),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildMainDev(double screenWidth) {
    double mainhPaddeing = screenWidth >= 820 ? 48 : 24;
    double widthboard() {
  final double minBoardWidth = 150;
  final double maxBoardWidth = 350;
  final double gapPerColumn = 12;
  
  double availableWidth = screenWidth - (mainhPaddeing * 2);
  
  // محاسبه تعداد ستون‌ها
  int calculateColumns() {
    // محاسبه تعداد ستون‌های ممکن بر اساس عرض min
    int possibleColumns = (availableWidth / minBoardWidth).floor();
    possibleColumns = possibleColumns.clamp(1, 5); // محدود کردن به 1-5 ستون
    
    // تطبیق با breakpoints طراحی
    if (availableWidth <= 340) return 1;
    if (availableWidth <= 600) return 2;
    if (availableWidth <= 820) return 3;
    if (availableWidth <= 1100) return 4;
    return 5;
  }
  
  final columns = calculateColumns();
  
  // محاسبه عرض برد با در نظر گرفتن گپ‌ها
  double totalGapWidth = columns * gapPerColumn;
  double boardWidth = (availableWidth - totalGapWidth) / columns;
  
  // اعمال محدودیت‌های min و max
  return boardWidth.clamp(minBoardWidth, maxBoardWidth);
}

    return Obx(() {
      // ✅ تغییر از StreamBuilder به Obx
      // گرفتن تیم‌ها از Controller
      final teams = mainController.repo.teams;
      // همه بردهای ستاره‌دار (بدون توجه به تیم)
      List<BoardModel> allStarredBoards = mainController.repo
          .getAllStarredBoards()
          .where((element) => element.deletedAt == null)
          .toList();
      if (teams.isEmpty) {
        return Center(child: MText(text: "تیمی وجود ندارد"));
      }
      return MScrollBar(
        alwaysVisible: true,
        showArrowButtons: false,
        showOnMobile: false,
        axis: Axis.vertical, // ← مهم
        verticalThickness: 10,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: mainhPaddeing),
          child: Align(
            alignment: Alignment.bottomRight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (allStarredBoards.isNotEmpty)
                  StarredBoardsUi(
                    widthboard: widthboard(),
                    boards: allStarredBoards,
                    key: ValueKey('starred-$starredRefreshKey'),
                  ),
                ...teams.map(
                  (team) => TeamUi(
                    key: ValueKey('team-${team.id}-$refreshKey'),
                    team: team,
                    boardWidth: widthboard(),
                    onChangedMenu: (p0) => setState(() {
                      showMenu = p0;
                      teamSelected = team;
                      mainController.selectTeam(team.id);
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

}
