import 'dart:async';
import 'package:flow/config.dart';
import 'package:flow/model/background_board.dart';
import 'package:flow/service/background_board_service.dart';
import 'package:flow/utils/background_decoration.dart';
import 'package:flow/model/team.dart';
import 'package:flow/service/board_service.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/width_a_height_context.dart';
import 'package:flow/widget/common/button_loading.dart';
import 'package:flow/widget/menus/board_screen/colors_menu.dart';
import 'package:flow/widget/menus/common/header_menus.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flow/widget/common/circle_loading.dart';
import 'package:flow/widget/common/custom_select.dart';
import 'package:flow/widget/common/icon.dart';
import 'package:flow/widget/common/scrollbar_side.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/common/text_field.dart';
import 'package:flutter/material.dart';

class CustomCreateBoard extends StatefulWidget {
  final Function(int) onChangedcreateMenu;
  final double screenWidth;
  final double screenHeight;
  final List<TeamModel>? teams;
  final TeamModel? teamSelect;

  const CustomCreateBoard({
    super.key,
    required this.onChangedcreateMenu,
    required this.screenWidth,
    required this.screenHeight,
    this.teams,
    this.teamSelect,
  });

  @override
  State<CustomCreateBoard> createState() => _CustomCreateBoardState();
}

class _CustomCreateBoardState extends State<CustomCreateBoard> {
  // کنترلرها
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  // داده‌های فرم
  String get _title => _titleController.text.trim();
  String? _selectedTeamId;
  String? _selectedVisibility;

  // وضعیت UI
  int _activeBackgroundMenu = 0; // 0=هیچ, 1=اصلی, 2=رنگ‌ها, 3=عکس‌ها
  bool _isTitleValid = false;

  // داده‌ها
  final List<BackgroundBoard> _backgrounds = BgBoardService.getAll();
  BackgroundBoard _selectedBackground = BgBoardService.getAll()[0];
  List<TeamModel> get _availableTeams => widget.teams ?? [];

  // محاسبه‌شده‌ها
  bool get _canCreateBoard =>
      _isTitleValid && (_selectedTeamId != null || widget.teamSelect != null);
  bool get _showTeamSelector => widget.teamSelect == null;
  TeamModel? get _currentTeam => widget.teamSelect;
  String get _currentTeamName => _currentTeam?.name ?? "انتخاب شده";

  @override
  void dispose() {
    _titleController.dispose();
    _searchController.dispose();
    // ✅ تغییر: حذف BackgroundStream.dispose()
    super.dispose();
  }

  // توابع کمکی (بدون تغییر)
  bool _isBackgroundSelected(BackgroundBoard background) {
    return _selectedBackground?.id == background.id;
  }

  bool _isVisibilitySelected(String visibility) {
    return _selectedVisibility == visibility;
  }

  Widget _buildTitle(String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [MText(text: text, fontSize: 15, fontWeight: FontWeight.w400)],
    );
  }

  double _calculateMargin() {
    if (widget.screenWidth < 375 && widget.screenWidth > 305) {
      return widget.screenWidth - 305;
    }
    if (widget.screenWidth < 305) {
      return 0;
    }
    return 70;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        StyleMenu(
          column: _backgrounds.isEmpty
              ? SizedBox(height: 450, child: MLoading())
              : _buildMenuBody(context),
          hpadding: 0,
          height: null,
          dynamicHeight: true,
        ),
        if (_activeBackgroundMenu != 0) _buildOverlay(),
        if (_activeBackgroundMenu == 2)
          ColorsMenu(
            onBackgroundSelected: (p0) => setState(() {
              _selectedBackground = p0;
            }),
            onClose: () => setState(() => _activeBackgroundMenu = 0),
            selectedBackgroundId: _selectedBackground.id,
            margin: _calculateMargin(),
          ),
      ],
    );
  }

  Widget _buildOverlay() {
    return GestureDetector(
      onTap: () => setState(() => _activeBackgroundMenu = 0),
      child: Container(
        width: double.infinity,
        height: widget.screenHeight,
        color: Colors.black12,
      ),
    );
  }

  Widget _buildMenuBody(context) {
    Widget column() {
      return MScrollBar(
        axis: Axis.vertical,
        alwaysVisible: true,
        child: Padding(
          padding: const EdgeInsets.only(right: 16.0, left: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildPreviewBackground(),
              const SizedBox(height: 12),
              _buildTitle("پس زمینه"),
              const SizedBox(height: 4),
              _buildBackgroundSuggestions(),
              const SizedBox(height: 12),
              _buildTitle("عنوان تخته"),
              const SizedBox(height: 4),
              _buildTitleField(),
              const SizedBox(height: 4),
              _buildTitleRequiredText(),
              const SizedBox(height: 8),
              if (_showTeamSelector) _buildTitle("تیم"),
              if (_showTeamSelector) _buildTeamSelector(),
              _buildTitle("قابلیت مشاهده"),
              const SizedBox(height: 4),
              _buildVisibilitySelector(),
              const SizedBox(height: 18),
              _buildCreateButton(),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildMenuHeader(),
        heightContext(context) > 606 ? column() : Expanded(child: column()),
      ],
    );
  }

  Widget _buildMenuHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: HeaderMenus(
        close: () {
          widget.onChangedcreateMenu(0);
        },
        title: "ایجاد تخته",
        back: () {
          widget.onChangedcreateMenu(1);
        },
        iconback: _showTeamSelector,
      ),
    );
  }

  Widget _buildPreviewBackground() {
    return Center(
      child: SizedBox(
        height: 120,
        width: 200,
        child: Container(
          decoration: imageDecoration(
            type: _selectedBackground!.type,
            value: _selectedBackground!.value,
            radius: mSradius,
          ),

          child: Center(
            child: Image.asset(
              "assets/images/boardpreview.png",
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackgroundSuggestions() {
    Widget buildMoreButton() {
      return MIcon(
        sizeHBox: 20,
        sizeWBox: 40,
        bgColor: ThemeHelper.mainBackground(context),
        icon: Icons.more_horiz_rounded,
        ontap: () => setState(() => _activeBackgroundMenu = 2),
      );
    }

    Widget buildSuggestion(int index) {
      final background = _backgrounds[index];
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3.0),
        child: InkWell(
          onTap: () => setState(() => _selectedBackground = background),
          borderRadius: BorderRadius.circular(mSradius - 4),
          child: Container(
            height: 32,
            width: 40,
            decoration: imageDecoration(
              type: background.type,
              value: background.value,
              radius: mSradius - 3,
            ),
            child: _isBackgroundSelected(background)
                ? Icon(Icons.check_rounded, size: 20, color: Colors.white)
                : null,
          ),
        ),
      );
    }

    return SizedBox(
      height: 32,
      width: 304,
      child: ListView.builder(
        reverse: true,
        scrollDirection: Axis.horizontal,
        itemCount: _backgrounds.length >= 5 ? 6 : _backgrounds.length,
        itemBuilder: (context, index) {
          // اگر 5 آیتم یا بیشتر داریم و این ششمین آیتم است
          if (_backgrounds.length >= 5 && index == 5) {
            return buildMoreButton();
          }

          // اگر کمتر از 5 آیتم داریم
          if (index < _backgrounds.length) {
            return buildSuggestion(index);
          }

          return const SizedBox();
        },
      ),
    );
  }

  // بقیه متدها دقیقاً مانند قبلی... (بدون تغییر)
  Widget _buildTitleField() {
    return SizedBox(
      height: 36,
      child: MTextField(
        autofocus: false,
        textInputAction:TextInputAction.done,
        controller: _titleController,
        directionality: TextDirection.rtl,
        textAlign: TextAlign.right,
        borderColor: !_isTitleValid ? Colors.red[400] : null,
        radius: mSpadding,
        onChanged: (value) {
          setState(() => _isTitleValid = value.trim().isNotEmpty);
        },
      ),
    );
  }

  Widget _buildTitleRequiredText() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        MText(
          text: "عنوان تخته ضروری است 👋",
          textAlign: TextAlign.right,
          fontSize: 12,
        ),
      ],
    );
  }

  Widget _buildTeamSelector() {
    return Container(
      margin: const EdgeInsets.only(bottom: 18, top: 4),
      height: 40,
      child: CustomSelect(
        width: 304,
        options: _availableTeams
            .map(
              (team) =>
                  SelectOption(value: team.id.toString(), label: team.name),
            )
            .toList(),
        onChanged: (value) => setState(() => _selectedTeamId = value),
        value: _selectedTeamId,
      ),
    );
  }

  Widget _buildVisibilitySelector() {
    return SizedBox(
      height: 40,
      child: CustomSelect(
        width: 304,
        options: [
          SelectOption(
            value: "private",
            label: "خصوصی",
            description: "فقط اعضای تخته می‌توانند این تخته را ببینند...",
            leading: Icon(
              Icons.lock_outline_rounded,
              color: !_isVisibilitySelected("private")
                  ? ThemeHelper.icon(context)
                  : Colors.white,
            ),
          ),
          SelectOption(
            value: "team",
            label: "تیم",
            description:
                "همه ی اعضای تیم $_currentTeamName می‌توانند برد را مشاهده و ویرایش کنند.",
            leading: Icon(
              Icons.group_outlined,
              color: !_isVisibilitySelected("team")
                  ? ThemeHelper.icon(context)
                  : Colors.white,
            ),
          ),
          SelectOption(
            value: "public",
            label: "عمومی",
            description: "همه افراد در اینترنت می‌توانند تخته را ببینند...",
            leading: Icon(
              Icons.public_rounded,
              color: !_isVisibilitySelected("public")
                  ? ThemeHelper.icon(context)
                  : Colors.white,
            ),
          ),
        ],
        onChanged: (value) => setState(() => _selectedVisibility = value),
        value: _selectedVisibility,
      ),
    );
  }

  Widget _buildCreateButton() {
    return SizedBox(
      height: 32,
      width: double.infinity,
      child: _canCreateBoard
          ? MBtnLoading(
              text: "ایجاد کنید",
              onPressed: _createBoard,
              radius: mSradius,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            )
          : Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(mSradius),
                color: ThemeHelper.secondBackground(context),
              ),
              child: Center(
                child: MText(
                  text: "ایجاد کنید",
                  color: ThemeHelper.mainText(context).withAlpha(80),
                ),
              ),
            ),
    );
  }

  Future<void> _createBoard() async {
    await BoardService.create(
      teamid: (_currentTeam?.id ?? _selectedTeamId!).toString(),
      title: _title,
      visibility: _selectedVisibility ?? "team",
      backgroundId: _selectedBackground.id.toString(),
    );
    widget.onChangedcreateMenu(0);
  }
}
