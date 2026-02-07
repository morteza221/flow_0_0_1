import 'package:flow/model/board.dart';
import 'package:flow/widget/home_screen/board_ui.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class StarredBoardsUi extends StatefulWidget {
  final double widthboard;
  final List<BoardModel> boards;

  const StarredBoardsUi({
    super.key,
    required this.widthboard,
    required this.boards,
  });

  @override
  State<StarredBoardsUi> createState() => _StarredBoardsUiState();
}

class _StarredBoardsUiState extends State<StarredBoardsUi> {
  @override
  Widget build(BuildContext context) {
    if (widget.boards.isEmpty) {
      return SizedBox.shrink();
    }
    return Container(
      margin: EdgeInsets.symmetric(vertical: 24),
      // padding: EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          MText(text: "تخته های ستاره دار", fontSize: 18,fontWeight: FontWeight.w400,),
          const SizedBox(height: 12),
          Wrap(
            direction: Axis.horizontal,
            runAlignment: WrapAlignment.center,
            alignment: WrapAlignment.start,
            textDirection: TextDirection.rtl,
            runSpacing: 12,
            spacing: 12,
            children: List.generate(widget.boards.length, (index) {
              final BoardModel board = widget.boards[index];
          
              return SizedBox(
                key: Key('starred-board-${board.id}'),
                width: widget.widthboard,
                child: MBoardUi(board: board)
              );
            }),
          ),
        ],
      ),
    );
  }
}
