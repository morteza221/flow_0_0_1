import 'package:flow/model/team.dart';
import 'package:flow/widget/menus/team_and_home_screen/custom_create_board.dart';
import 'package:flow/widget/menus/team_and_home_screen/main_create_menu_board.dart';
import 'package:flow/widget/menus/team_and_home_screen/team_members.dart';
import 'package:flow/widget_menus/team_and_home_screen/account_menu.dart';
import 'package:flow/widget_menus/team_and_home_screen/create_team.dart';
import 'package:flow/widget_menus/team_and_home_screen/guide.dart';
import 'package:flow/widget_menus/team_and_home_screen/main_tampelete_menu.dart';
import 'package:flow/widget_menus/team_and_home_screen/more_menu.dart';
import 'package:flow/widget_menus/team_and_home_screen/notification.dart';
import 'package:flow/widget_menus/team_and_home_screen/update_team.dart';
import 'package:flutter/material.dart';

class ManagerMenu extends StatelessWidget {
  final int showMenu;
  final double screenWidth;
  final double screenHeight;
  final List<TeamModel> teams;
  final TeamModel? teamSelected;
  final Function(int) onMenuChanged;
  final Function(int)? onThemeChanged;

  const ManagerMenu({
    super.key,
    required this.showMenu,
    required this.screenWidth,
    required this.screenHeight,
    required this.teams,
    this.teamSelected,
    required this.onMenuChanged,
    this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (showMenu == 0) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        onMenuChanged(0);
      },
      behavior: HitTestBehavior.opaque,

      child: Container(color: Colors.black26, child: _buildMenuContent()),
    );
  }

  Widget _buildMenuContent() {
    switch (showMenu) {
      case 1:
        return MainCreateMenuBoard(onChanged: onMenuChanged);
      case 2:
        return CustomCreateBoard(
          teams: teams,
          teamSelect: teamSelected,
          screenHeight: screenHeight,
          screenWidth: screenWidth,
          onChangedcreateMenu: onMenuChanged,
        );
      case 3:
        return MainTampeleteMenuBoard(onChanged: onMenuChanged);
      case 4:
        return MoreMenu(accountMenu: onMenuChanged);
      case 5:
        return MainAccountMenu(
          screenWidth: screenWidth,
          onChanged: onMenuChanged,
          onChangedTheme: (p0) {
            onThemeChanged!(p0);
          },
        );
      case 6:
        return NotificationMenu(screenWidth: screenWidth);
      case 7:
        return GuideMenu(screenWidth: screenWidth);
      case 8:
        return CreateTeam(onChangedMenu: onMenuChanged);
      case 9:
        return UpdateTeamMenu(
          team: teamSelected!,
          onChangedMenu: onMenuChanged,
        );
      case 10:
        return TeamMembersMenu(
          onChangedMenu: onMenuChanged,
          teamId: teamSelected!.id,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
