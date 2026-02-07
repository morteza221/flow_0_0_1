import 'dart:async';
import 'package:flow/config.dart';
import 'package:flow/service/list_service.dart';
import 'package:flow/theme/dark_color.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/widget/common/btn.dart';
import 'package:flow/widget/common/icon.dart';
import 'package:flow/widget/menus/relations_w_cards/card_menu.dart';
import 'package:flow/widget/menus/board_screen/manager_board_menu.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/common/text_button.dart';
import 'package:flow/widget/common/text_field.dart';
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
import 'package:flow/widget/menus/team_and_home_screen/manager_menu.dart';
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
  Worker? _listsWorker;
  Worker? _teamsWorker;
  Worker? _currentTeamWorker;
  int refreshKey = 0;

  @override
  void initState() {
    super.initState();

    // راه‌اندازی گوش‌دهنده‌ها
    _setupListeners();

    // بارگذاری اولیه داده‌ها با تاخیر
    Future.delayed(Duration.zero, () {
      _initializeData();
    });
  }

  void _setupListeners() {
    // گوش دادن به تغییرات لیست‌های این برد
    _listsWorker = ever(mainController.repo.listsByBoard, (_) {
      if (mounted) {
        setState(() {
          refreshKey++; // برای force rebuild لیست‌ها
        });
      }
    });

    // گوش دادن به تغییرات تیم‌ها
    _teamsWorker = ever(mainController.repo.teams, (_) {
      if (mounted) {
        setState(() {
          teams = mainController.repo.teams;
        });
      }
    });

    // گوش دادن به تغییرات تیم فعلی
    _currentTeamWorker = ever(mainController.repo.currentTeam, (_) {
      if (mounted) {
        setState(() {
          team = mainController.repo.currentTeam.value;
        });
      }
    });
  }

  Future<void> _initializeData() async {
    try {
      // انتخاب تیم این برد
      mainController.selectTeam(widget.board.teamId);

      // بارگذاری لیست‌های آرشیو شده
      mainController.getArchivedListsByBoard(widget.board.id);

      if (mounted) {
        setState(() {
          teams = mainController.repo.teams;
          team = mainController.repo.currentTeam.value;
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
    final allLists = mainController.repo.listsByBoard[widget.board.id] ?? [];
    return allLists.where((list) => list.deletedAt == null).toList();
  }

  BoardModel currentBoard() {
    board = mainController.getBoardById(widget.board.id);
    return board ?? widget.board;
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
      mainController.optimisticUpdateBoardFields(
        boardId: currentBoard().id,
        title: newTitle,
      );

      setState(() {
        newTitleBoard = newTitle;
        isEditTitleBoard = false;
      });

      AsyncQueue.addToQueue(
        task: () async {
          await BoardService.edit(boardId: currentBoard().id.toString(), title: newTitle);
        },
      );
    }
  }

  @override
  void dispose() {
    // حذف Workerها برای جلوگیری از memory leak
    _listsWorker?.dispose();
    _teamsWorker?.dispose();
    _currentTeamWorker?.dispose();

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
            : Stack(
                children: [
                  Column(
                    children: [
                      _buildAppHeader(screenWidth),
                      if (currentBoard().deletedAt != null)
                        _buildDeletedBoardNotification(),
                      _buildBoardHeader(screenWidth),

                      if (board!.deletedAt == null)
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              FocusScope.of(context).unfocus();
                              showCreateListField = false;
                              handleTitleUpdate();
                            },
                            behavior: HitTestBehavior.opaque,
                            child: Obx(() {
                              // استفاده از Obx برای reactive شدن
                              final activeLists = _getActiveLists();
                              return _buildLists(activeLists);
                            }),
                          ),
                        ),
                    ],
                  ),

                  if (showMenu > 0)
                    _buildManagerAppMenu(screenWidth, screenHeight),
                  if (showBoardMenus != 0) _buildManagerBoardMenu(),
                  if (showCardMenus == 1)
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
              ),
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

  Widget _buildBoardHeader(screenWidth) {
    return BoardHeader(
      boardId: widget.board.id,
      screenWidth: screenWidth,
      onChangedMenu: (p0) {
        setState(() {
          showBoardMenus = p0;
          showMenu = 0;
        });
      },
    );
  }

  Widget _buildManagerBoardMenu() {
    return Positioned.fill(
      child: ManagerBoardMenu(
        showMenu: showBoardMenus,
        boardId: widget.board.id,
        onMenuChanged: (p0) => setState(() {
          showBoardMenus = p0;
        }),
      ),
    );
  }

  Widget _buildDeletedBoardNotification() {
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
                mainController.addOrUpdateBoard(
                  board!.copyWith(deletedAt: null),
                );
                AsyncQueue.addToQueue(
                  task: () async {
                    await BoardService.restore(board!.id, context);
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

  Widget _buildLists(List<ListModel> lists) {
    return SnapScroll(
      key: ValueKey(
        'snap-scroll-$refreshKey',
      ), // استفاده از key برای force rebuild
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
                  }),
                  color: darkColors.mainText,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  radius: mSradius,
                  bgColor: Colors.white24,
                  beforeWidget: Icon(Icons.add, color: darkColors.mainText, size: 20,),
                ),
              ),
            ],
          );
        }
        return ListUi(
          key: ValueKey('list-${lists[index].id}-$refreshKey'),
          list: lists[index],
          archiveList: (p0) {},
          selectedCardId: (p0) {
            setState(() {
              selectedCardId = p0;
            });
          },
          onChangedMenu: (p0) {
            setState(() => showCardMenus = p0);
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

  void _createList()async {
              await ListService.create(widget.board.id, listTitle);

    // ارسال به سرور
    // AsyncQueue.addToQueue(
    //   task: () async {
    //     try {
    //       await ListService.create(widget.board.id, listTitle);
    //       print('✅ لیست ایجاد شد: $listTitle');
    //     } catch (e) {
    //       print('❌ خطا در ایجاد لیست: $e');
    //     }
    //   },
    // );
  }
}
