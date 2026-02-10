import 'package:flow/config.dart';
import 'package:flow/model/team.dart';
import 'package:flow/theme/light_color.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/dd.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/widget/home_screen/board_ui.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TeamUi extends StatefulWidget {
  final TeamModel team;
  final double boardWidth;
  final Function(int) onChangedMenu;
  const TeamUi({
    super.key,
    required this.team,
    required this.boardWidth,
    required this.onChangedMenu,
  });

  @override
  State<TeamUi> createState() => _TeamUiState();
}

class _TeamUiState extends State<TeamUi> {
  final MainController mainController = Get.find<MainController>();
  
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isCurrentTeam = mainController.currentTeam.value?.id == widget.team.id;
      
      // ✅ تغییر: بردها را از MainController می‌گیریم
      final boards = mainController.getBoardsByTeam(widget.team.id)
          .where((b) => b.deletedAt == null)
          .toList();
      
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            GestureDetector(
              onTap: () {
                mainController.selectTeam(widget.team.id);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: isCurrentTeam
                      ? ThemeHelper.mainBackground(context).withAlpha(25)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(mSradius),
                ),
                child: MText(
                  text: widget.team.name,
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            const SizedBox(height: 12),
            options(widget.team),
            const SizedBox(height: 12),
            
            // ✅ استفاده از boards جدید
            if (boards.isEmpty) boardempty(widget.team),
            if (boards.isNotEmpty)
              Wrap(
                direction: Axis.horizontal,
                runAlignment: WrapAlignment.start,
                alignment: WrapAlignment.start,
                textDirection: TextDirection.rtl,
                runSpacing: 12,
                spacing: 12,
                children: List.generate(boards.length, (index) {
                  final board = boards[index];
                  return SizedBox(
                    width: widget.boardWidth,
                    child: MBoardUi(board: board),
                  );
                }),
              ),
          ],
        ),
      );
    });
  }

  Widget boardempty(TeamModel team) {
    return InkWell(
      hoverColor: ThemeHelper.hover(context),
      borderRadius: BorderRadius.circular(mSradius),
      onTap: () {
        mainController.selectTeam(team.id);
        widget.onChangedMenu(2);
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(mSradius),
          color: ThemeHelper.secondBackground(context).withAlpha(120),
        ),
        height: 108,
        width: widget.boardWidth,
        child: Center(child: MText(text: "افزودن برد جدید")),
      ),
    );
  }

  Widget options(TeamModel selectedTeam) {
    List optionTeam = [
      [
        "اعضاء",
        () {
          mainController.selectTeam(selectedTeam.id);
          widget.onChangedMenu(10);
          dd(selectedTeam.id);
        },
      ],
      [
        "تنظیمات",
        () async {
          mainController.selectTeam(selectedTeam.id);
          widget.onChangedMenu(9);
        },
      ],
      [
        "افزودن تخته",
        () {
          mainController.selectTeam(selectedTeam.id);
          widget.onChangedMenu(2);
        },
      ],
      [
        "ارتقاء",
        () {
          mainController.selectTeam(selectedTeam.id);
        },
      ],
    ];

    return Wrap(
      runAlignment: WrapAlignment.center,
      alignment: WrapAlignment.start,
      textDirection: TextDirection.rtl,
      runSpacing: 6,
      spacing: 12,
      children: List.generate(optionTeam.length, (index) {
        return SizedBox(
          width: widget.boardWidth,
          child: InkWell(
            borderRadius: BorderRadius.circular(mSradius),
            hoverColor: lightColors.hover,
            onTap: optionTeam[index][1],
            child: Container(
              height: 32,
              decoration: BoxDecoration(
                color: index == 3
                    ? upgrade
                    : ThemeHelper.mainText(context).withAlpha(10),
                borderRadius: BorderRadius.circular(mSradius),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  MText(text: optionTeam[index][0]),
                  const SizedBox(width: 12),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}