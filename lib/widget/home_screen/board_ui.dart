import 'package:flow/config.dart';
import 'package:flow/model/board.dart';
import 'package:flow/screen/mobile/board.dart';
import 'package:flow/service/board_service.dart';
import 'package:flow/theme/light_color.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/async_queue.dart';
import 'package:flow/utils/background_decoration.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/utils/singelton/board_observer.dart';
import 'package:flow/widget/common/icon.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MBoardUi extends StatefulWidget {
  final BoardModel board;
  const MBoardUi({super.key, required this.board});

  @override
  State<MBoardUi> createState() => _MBoardUiState();
}

class _MBoardUiState extends State<MBoardUi> {
  bool updating = false;
  final MainController _teamController = Get.find<MainController>();

  @override
  void initState() {
    super.initState();
  }
BoardModel? realBoard(){
    return MainController().getBoardById(widget.board.id);

}
  bool isStarred() {
    final isStarred = realBoard()?.isStarred ?? widget.board.isStarred;
    return isStarred!;
  }

  // method
  void _toggleStarred() async {
    if (realBoard() == null||updating) return;

    final newStarredStatus = !isStarred();

    _teamController.optimisticUpdateBoardFields(
      boardId: widget.board.id,
      isStarred: newStarredStatus,
    );

    setState(() {});

    AsyncQueue.addToQueue(
      task: () async {
        await BoardService.toggleStarred(widget.board.id);
        BoardsObserver().notifyStarChanged();
        setState(() => updating = false);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(mLradius),
      hoverColor: lightColors.hover,
      onTap: () {
        MainController().selectTeam(widget.board.id);
        Get.to(() => BoardScreen(board: widget.board));
      },
      child: mainBody(),
    );
  }

  Widget mainBody() {
    return Ink(
      height: 108,
      decoration:
          imageDecoration(
            type: widget.board.background.type,
            value: widget.board.background.value,
            radius: mLradius,
          ).copyWith(
            border: Border.all(
              color: ThemeHelper.mainText(context),
              width: 0.2,
            ),
          ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [star(), nameBoard()],
      ),
    );
  }

  Widget star() {
    return Container(
      margin: EdgeInsets.only(left: 7, top: 7),
      child: MIcon(
        ontap: _toggleStarred,
        // isLoading: updating,
        icon: isStarred() ? Icons.star_rate_rounded : Icons.star_border_rounded,
        sizeIcon: 18,
        sizeHBox: 24,
        sizeWBox: 24,
        color: Colors.white,
      ),
    );
  }

  Widget nameBoard() {
    return Ink(
      height: 36,
      decoration: BoxDecoration(
        color: ThemeHelper.secondBackground(context),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(mLradius),
          bottomRight: Radius.circular(mLradius),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: MText(
              text: widget.board.title,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
