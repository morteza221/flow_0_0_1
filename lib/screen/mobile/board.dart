import 'dart:async';
import 'package:flow/config.dart';
import 'package:flow/service/list_service.dart';
import 'package:flow/theme/dark_color.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/widget/common/btn.dart';
import 'package:flow/widget/common/icon.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/common/text_button.dart';
import 'package:flow/widget/common/text_field.dart';
import 'package:flow/widget/menus/board_screen/manager_board_menu.dart';
import 'package:flow/widget/menus/relations_w_cards/card_menu.dart';
import 'package:flow/widget/menus/team_and_home_screen/manager_menu.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:flow/model/board.dart';
import 'package:flow/model/list.dart';
import 'package:flow/model/team.dart';
import 'package:flow/service/board_service.dart';
import 'package:flow/utils/async_queue.dart';
import 'package:flow/utils/background_decoration.dart';
import 'package:flow/widget/board_screen/board_header.dart';
import 'package:flow/widget/board_screen/list.dart';
import 'package:flow/widget/common/snap_scroll.dart';
import 'package:flow/widget/common/app_header.dart';
import 'package:flow/widget/common/circle_loading.dart';
import 'package:flow/utils/width_a_height_context.dart';

class BoardScreen extends StatefulWidget {
  final BoardModel board;
  const BoardScreen({super.key, required this.board});

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  final TextEditingController _newTitleController = TextEditingController();
  final TextEditingController _listTitleController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String get newTitle => _newTitleController.text.trim();
  String get listTitle => _listTitleController.text.trim();
  
  int showMenu = 0;
  int showBoardMenus = 0;
  int showCardMenus = 0;
  bool isLoading = true;
  bool showCreateListField = false;
  
  List<TeamModel> teams = [];
  MainController mainController = Get.find<MainController>();
  BoardModel? board;
  TeamModel? team;
  String? newTitleBoard;
  int? selectedCardId;
  bool isEditTitleBoard = false;

  // Workerها برای گوش دادن به تغییرات
  Worker? _teamsWorker;
  int refreshKey = 0;

  @override
  void initState() {
    super.initState();

    // راه‌اندازی گوش‌دهنده‌ها
    _setupListeners();

    // بارگذاری اولیه داده‌ها
    _initializeData();
  }

  void _setupListeners() {
    // گوش دادن به تغییرات تیم‌ها
    _teamsWorker = ever(mainController.teams, (_) {
      if (mounted) {
        setState(() {
          teams = mainController.teams;
        });
      }
    });
  }

  Future<void> _initializeData() async {
    try {
      // انتخاب تیم این برد
      mainController.selectTeam(widget.board.teamId);

      if (mounted) {
        setState(() {
          teams = mainController.teams;
          team = mainController.currentTeam.value;
          isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Error initializing board data: $e');
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // گرفتن لیست‌های فعال (غیرآرشیو شده)
  List<ListModel> _getActiveLists() {
    return mainController.getListsByBoard(widget.board.id)
        .where((list) => list.deletedAt == null)
        .toList();
  }

  // گرفتن برد به‌روز شده
  BoardModel currentBoard() {
    return mainController.getBoardById(widget.board.id) ?? widget.board;
  }

  String currentVisibility() {
    return currentBoard().visibility;
  }

  String currentTitleBoard() {
    return newTitleBoard ?? currentBoard().title;
  }

  void handleTitleUpdate() async {
    if (isEditTitleBoard &&
        (newTitle.isEmpty || newTitle == currentBoard().title)) {
      setState(() {
        isEditTitleBoard = false;
      });
      return;
    }

    if (isEditTitleBoard && newTitle.isNotEmpty) {
      // به‌روزرسانی اپتیمایستیک - نیاز دارید این متد را به MainController اضافه کنید
      _optimisticUpdateBoardTitle(newTitle);

      setState(() {
        newTitleBoard = newTitle;
        isEditTitleBoard = false;
      });

      // ارسال به سرور
      AsyncQueue.addToQueue(
        task: () async {
          await BoardService.edit(
            boardId: currentBoard().id.toString(), 
            title: newTitle
          );
        },
      );
    }
  }

  // متد کمکی برای به‌روزرسانی اپتیمایستیک عنوان برد
  void _optimisticUpdateBoardTitle(String title) {
    final currentBoard = this.currentBoard();
    final updatedBoard = currentBoard.copyWith(title: title);
    
    // اینجا نیاز دارید متد addOrUpdateBoard را به HiveController اضافه کنید
    // یا مستقیماً از MainController استفاده کنید
    mainController.hive.saveBoard(updatedBoard);
    
    // UI را به‌روزرسانی کنید
    setState(() {
      board = updatedBoard;
    });
  }

  @override
  void dispose() {
    // حذف Workerها برای جلوگیری از memory leak
    _teamsWorker?.dispose();

    _listTitleController.dispose();
    _newTitleController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = widthContext(context);
    double screenHeight = heightContext(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: imageDecoration(
          type: currentBoard().background.type,
          value: currentBoard().background.value,
        ),
        child: isLoading
            ? Center(child: MLoading(color: Colors.white))
            : Obx(() {
                // استفاده از Obx برای reactive شدن
                final currentBoardValue = currentBoard();
                return Stack(
                  children: [
                    Column(
                      children: [
                        _buildAppHeader(screenWidth),
                        if (currentBoardValue.deletedAt != null)
                          _buildDeletedBoardNotification(currentBoardValue),
                        _buildBoardHeader(screenWidth, currentBoardValue),

                        if (currentBoardValue.deletedAt == null)
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                FocusScope.of(context).unfocus();
                                showCreateListField = false;
                                handleTitleUpdate();
                              },
                              behavior: HitTestBehavior.opaque,
                              child: _buildLists(),
                            ),
                          ),
                      ],
                    ),

                    if (showMenu > 0)
                      _buildManagerAppMenu(screenWidth, screenHeight),
                    if (showBoardMenus != 0) 
                      _buildManagerBoardMenu(currentBoardValue),
                    if (showCardMenus == 1 && selectedCardId != null)
                      Positioned.fill(
                        child: CardMenu(
                          onChangedMenu: (p0) {
                            setState(() {
                              showCardMenus = p0;
                            });
                          },
                          cardId: selectedCardId!,
                          boardId: widget.board.id,
                        ),
                      ),
                  ],
                );
              }),
      ),
    );
  }

  Widget _buildAppHeader(screenWidth) {
    return AppHeader(
      screenWidth: screenWidth,
      onChangedMenu: (p0) {
        setState(() {
          showMenu = p0;
        });
      },
    );
  }

  Widget _buildManagerAppMenu(screenWidth, screenHeight) {
    return Positioned.fill(
      child: ManagerMenu(
        showMenu: showMenu,
        screenWidth: screenWidth,
        screenHeight: screenHeight,
        teams: teams,
        onMenuChanged: (p0) => setState(() {
          showMenu = p0;
        }),
        onThemeChanged: (p0) => setState(() {}),
      ),
    );
  }

  Widget _buildBoardHeader(screenWidth, BoardModel currentBoard) {
    return BoardHeader(
      boardId: currentBoard.id,
      screenWidth: screenWidth,
      onChangedMenu: (p0) {
        setState(() {
          showBoardMenus = p0;
          showMenu = 0;
        });
      },
    );
  }

  Widget _buildManagerBoardMenu(BoardModel currentBoard) {
    return Positioned.fill(
      child: ManagerBoardMenu(
        showMenu: showBoardMenus,
        boardId: currentBoard.id,
        onMenuChanged: (p0) => setState(() {
          showBoardMenus = p0;
        }),
      ),
    );
  }

  Widget _buildDeletedBoardNotification(BoardModel currentBoard) {
    return Material(
      child: Ink(
        color: Colors.blueGrey[900],
        height: 48,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(mSradius),
              hoverColor: darkColors.hover,
              onTap: () {
                // بازگردانی برد
                final restoredBoard = currentBoard.copyWith(deletedAt: null);
                mainController.hive.saveBoard(restoredBoard);
                
                AsyncQueue.addToQueue(
                  task: () async {
                    await BoardService.restore(currentBoard.id, context);
                  },
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8.0,
                  vertical: 4,
                ),
                child: MText(text: "بازگردانی"),
              ),
            ),
            SizedBox(width: 7),
            MText(
              text: widthContext(context) > 500
                  ? "این برد بسته شده است. برای اعمال تغییرات آن را دوباره باز کنید."
                  : "این برد بسته شده است",
            ),
            SizedBox(width: 7),
            Icon(Icons.info_outline, size: 20, color: Colors.blue),
          ],
        ),
      ),
    );
  }

  Widget _buildLists() {
    final lists = _getActiveLists();
    
    return SnapScroll(
      key: ValueKey('snap-scroll-${lists.length}-$refreshKey'),
      itemCount: lists.length + 1,
      itemBuilder: (context, index) {
        if (index == lists.length && showCreateListField) {
          return Column(
            children: [
              Material(
                borderRadius: BorderRadius.circular(mSradius),
                child: Ink(
                  width: 280,
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(mSradius),
                    color: ThemeHelper.mainBackground(context),
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 36,
                          child: MTextField(
                            directionality: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            controller: _listTitleController,
                            radius: mSradius,
                            onSubmitted: (_) {
                              if (listTitle.isNotEmpty) {
                                _createList();
                                _listTitleController.clear();
                                setState(() {
                                  showCreateListField = false;
                                });
                              }
                            },
                          ),
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            MBtn(
                              text: "افزودن",
                              onprossed: () {
                                if (listTitle.isNotEmpty) {
                                  _createList();
                                  _listTitleController.clear();
                                  setState(() {
                                    showCreateListField = false;
                                  });
                                }
                              },
                              radius: mSradius - 2,
                              fontSize: 14,
                            ),
                            SizedBox(width: 6),
                            MIcon(
                              icon: Icons.close,
                              ontap: () => setState(() {
                                showCreateListField = false;
                                _listTitleController.clear();
                              }),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }
        
        if (index == lists.length && !showCreateListField) {
          return Column(
            children: [
              SizedBox(
                width: 280,
                height: 36,
                child: MTextBtn(
                  text: "افزودن لیست",
                  onprossed: () => setState(() {
                    showCreateListField = true;
                    Future.delayed(Duration(milliseconds: 100), () {
                      FocusScope.of(context).requestFocus(FocusNode());
                    });
                  }),
                  color: darkColors.mainText,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  radius: mSradius,
                  bgColor: Colors.white24,
                  beforeWidget: Icon(
                    Icons.add, 
                    color: darkColors.mainText, 
                    size: 20,
                  ),
                ),
              ),
            ],
          );
        }
        
        return ListUi(
          key: ValueKey('list-${lists[index].id}'),
          list: lists[index],
          archiveList: (_) {
            // آرشیو کردن لیست - باید این متد را اضافه کنید
          },
          selectedCardId: (cardId) {
            setState(() {
              selectedCardId = cardId;
            });
          },
          onChangedMenu: (menuValue) {
            setState(() => showCardMenus = menuValue);
          },
        );
      },

      showScrollbar: true,
      speedFactor: 0.65,
      thickness: 10,
      snapDuration: Duration(milliseconds: 350),
      snapCurve: Curves.easeOutBack,
      mouseWheelSensitivity: 1.2,
      snapEnabled: true,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6),
      physics: const ClampingScrollPhysics(),
    );
  }

  Future<void> _createList() async {
    if (listTitle.isEmpty) return;
    
    try {
      // ایجاد لیست در سرور
      await ListService.create(widget.board.id, listTitle);
      print('✅ لیست ایجاد شد: $listTitle');
    } catch (e) {
      print('❌ خطا در ایجاد لیست: $e');
    }
  }
}