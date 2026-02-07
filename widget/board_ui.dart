import 'package:flow/config.dart';
import 'package:flow/model/board.dart';
import 'package:flow/screen/mobile/board.dart';
import 'package:flow/service/board_service.dart';
import 'package:flow/theme/light_color.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/color_convert.dart';
import 'package:flow/utils/gradient.dart';
import 'package:flow/widget/common/circle_loading.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MBoardUi extends StatefulWidget {
  final BoardModel board;
  final VoidCallback onStarred;
  const MBoardUi({super.key, required this.board, required this.onStarred});

  @override
  State<MBoardUi> createState() => _MBoardUiState();
}

class _MBoardUiState extends State<MBoardUi> {
  late bool isStarred;
  bool updating = false;

  @override
  void initState() {
    super.initState();
    isStarred = widget.board.isStarred!;
  }

  Future<void> _toggleStarred() async {
    if (updating) return;

    final bool previousState = isStarred;

    setState(() {
      isStarred = !isStarred;
      updating = true;
    });

    try {
      await BoardService.toggleStarred(widget.board.id);
      widget.onStarred;
    } catch (error) {
      setState(() {
        isStarred = previousState;
      });
    } finally {
      setState(() {
        updating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(mLradius),
      hoverColor: lightColors.hover,
      onTap: () {
        Get.to(() => BoardScreen(board: widget.board,));
      },
      child: mainBody(),
    );
  }

  Widget mainBody() {
    return Ink(
      height: 108,
      decoration: BoxDecoration(
        color: widget.board.background.type == "color"
            ? parseColor(widget.board.background.value)
            : null,
        gradient: widget.board.background.type == "gradient"
            ? parseGradient(widget.board.background.value)
            : null,
        image: widget.board.background.type == "image"
            ? DecorationImage(
                image: AssetImage(widget.board.background.value),
                fit: BoxFit.cover,
              )
            : null,
        borderRadius: BorderRadius.circular(mLradius),
        border: Border.all(color: ThemeHelper.border(context), width: 0.5),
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
      margin: EdgeInsets.only(top: 7, left: 7),
      height: 26,
      width: 26,
      decoration: BoxDecoration(
        color: lightColors.hover,
        borderRadius: BorderRadius.circular(mSradius),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(mSradius),
        onTap: _toggleStarred, // فقط اینجا toggle رو صدا بزن
        child: updating
            ? MLoading(size: 16)
            : Icon(
                isStarred ? Icons.star_rate_rounded : Icons.star_border_rounded,
                size: 20,
                color: isStarred
                    ? Colors.amberAccent
                    : ThemeHelper.border(context),
              ),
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [MText(text: widget.board.title)],
        ),
      ),
    );
  }
}
