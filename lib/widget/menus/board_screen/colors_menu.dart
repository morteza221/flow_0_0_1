import 'package:flow/config.dart';
import 'package:flow/model/background_board.dart';
import 'package:flow/service/background_board_service.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/background_decoration.dart';
import 'package:flow/widget/common/circle_loading.dart';
import 'package:flow/widget/common/scrollbar_side.dart';
import 'package:flow/widget/menus/common/header_menus.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flutter/material.dart';

class ColorsMenu extends StatefulWidget {
  final int? selectedBackgroundId;
  final Function(BackgroundBoard) onBackgroundSelected;
  final VoidCallback onClose;
  final double margin;

  const ColorsMenu({
    super.key,
    this.selectedBackgroundId,
    required this.onBackgroundSelected,
    required this.onClose,
    required this.margin,
  });

  @override
  State<ColorsMenu> createState() => _ColorsMenuState();
}

class _ColorsMenuState extends State<ColorsMenu> {
  List<BackgroundBoard> colors = BgBoardService.getAllColors();
  List<BackgroundBoard> gradients = BgBoardService.getAllGradient();
  BackgroundBoard? selected;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(onTap: (){
          widget.onClose();
        },child: Container(color:  Colors.black12,),),
        StyleMenu(
          marginL: widget.margin,
          height: 460,
          marginT: 103,
          hpadding: 0,
          marginR: 0,
          column: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 3),
              Expanded(
                child: BgBoardService.getAll().isEmpty
                    ? Center(child: MLoading())
                    : MScrollBar(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 12.0),
                          child: Column(
                            children: [
                              if (colors.isNotEmpty) _buildColorSection(),
                              if (colors.isNotEmpty && gradients.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Container(
                                  width: 280,
                                  height: 1,
                                  color: ThemeHelper.secondBackground(context),
                                ),
                                const SizedBox(height: 12),
                              ],
                              if (gradients.isNotEmpty) _buildGradientSection(),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: HeaderMenus(close: widget.onClose, title: "رنگ ها"),
    );
  }

  Widget _buildColorSection() {
    return Wrap(
      alignment: WrapAlignment.end,
      runSpacing: 0,
      spacing: 0,
      children: colors.map((bg) => _buildItem(bg)).toList(),
    );
  }

  Widget _buildGradientSection() {
    if (gradients.isEmpty) return const SizedBox();

    return Wrap(
      alignment: WrapAlignment.end,
      runSpacing: 0,
      spacing: 0,
      children: gradients.map((bg) => _buildItem(bg)).toList(),
    );
  }

  Widget _buildItem(BackgroundBoard bg) {
    final isSelected = selected?.id == bg.id;

    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: InkWell(
        onTap: () {
          setState(() => selected = bg);
          widget.onBackgroundSelected(bg);
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 56,
          width: 83,
          decoration: imageDecoration(
            type: bg.type,
            value: bg.value,
            radius: mLradius,
          ),
          child: isSelected
              ? const Icon(Icons.check_rounded, size: 20, color: Colors.white)
              : null,
        ),
      ),
    );
  }
}
