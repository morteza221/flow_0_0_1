import 'package:flow/utils/check_access.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flutter/material.dart';
import 'package:flow/config.dart';
import 'package:flow/model/team.dart';
import 'package:flow/service/team.dart';
import 'package:flow/theme/dark_color.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/common/button_loading.dart';
import 'package:flow/widget/menus/common/header_menus.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flow/widget/common/btn.dart';
import 'package:flow/widget/common/icon.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/common/text_field.dart';
import 'package:get/get.dart';

class UpdateTeamMenu extends StatefulWidget {
  final Function(int) onChangedMenu;
  final TeamModel team;

  const UpdateTeamMenu({
    super.key,
    required this.onChangedMenu,
    required this.team,
  });

  @override
  State<UpdateTeamMenu> createState() => _UpdateTeamMenuState();
}

class _UpdateTeamMenuState extends State<UpdateTeamMenu> {
  // Controllers for text fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  // Getters for cleaned text
  String get name => _nameController.text.trim();
  String get desc => _descController.text.trim();

  // State variables
  bool correctTitle = false;
  bool isEditting = false;
  TeamModel? team;

  TeamModel currentTeam() {
    return team ?? widget.team;
  }

  bool isPublic() {
    if (team == null) {
      return widget.team.isPublic == "0" ? false : true;
    }
    return team!.isPublic == "0" ? false : true;
  }

  @override
  dispose() {
    _nameController.clear();
    _descController.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: StyleMenu(
        marginT: 0,
        wpadding: 0,
        hpadding: 20,
        column: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              header(),
              const SizedBox(height: 12),
              // Show either edit mode or display mode
              isEditting ? edit() : show(),
              line(),
              visibility(),
              if (CheckAccess.deleteTeam(widget.team)) line(),
              if (CheckAccess.deleteTeam(widget.team)) deleteTeam(),
              SizedBox(height: CheckAccess.deleteTeam(widget.team) ? 12 : 24),
            ],
          ),
        ),
      ),
    );
  }

  //header menu
  Widget header() {
    return HeaderMenus(
      close: () {
        widget.onChangedMenu(0);
      },
      title: "ویرایش تیم",
    );
  }

  // titlies menu
  Widget titles(
    String title, {
    MainAxisAlignment mainAxisAlignment = MainAxisAlignment.end,
  }) {
    return Row(
      mainAxisAlignment: mainAxisAlignment,
      children: [MText(text: title, fontSize: 15, fontWeight: FontWeight.w400)],
    );
  }

  //line
  Widget line() {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      color: ThemeHelper.secondBackground(context),
    );
  }

  // Display mode - shows team information in read-only format
  Widget show() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Header row with edit button and team info
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Edit button
            if (CheckAccess.editTeam(widget.team.id))
              MIcon(
                icon: Icons.mode_edit_outline_outlined,
                ontap: () {
                  setState(() {
                    isEditting = true;
                    // Initialize controllers with current team data
                    _nameController.text = currentTeam().name;
                    _descController.text =
                        currentTeam().description == "" ||
                            currentTeam().description == "null"
                        ? ""
                        : currentTeam().description;
                    // Validate title
                    correctTitle = name.isNotEmpty;
                  });
                },
              ),
            // Team info display
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: MText(
                      text: currentTeam().name,
                      fontSize: 20,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Team avatar
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: GradientHelper.getByIndex(1),
                      borderRadius: BorderRadius.circular(mSradius),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        MText(
                          text: currentTeam().name.split("")[0],
                          fontSize: 32,
                          color: darkColors.mainText,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Team description
        MText(
          text:
              currentTeam().description == "" ||
                  currentTeam().description == "null"
              ? "توضیحات"
              : currentTeam().description,
          textAlign: TextAlign.justify,
          color: currentTeam().description == ""
              ? ThemeHelper.mainText(context).withAlpha(100)
              : ThemeHelper.mainText(context),
        ),
      ],
    );
  }

  //edit team
  Widget edit() {
    Widget nameTextField() {
      return SizedBox(
        height: 36,
        child: MTextField(
          controller: _nameController,
          inputType: TextInputType.text,
          directionality: TextDirection.rtl,
          textAlign: TextAlign.right,
          borderColor: !correctTitle ? Colors.red[400] : null,
          radius: mSpadding,
          onChanged: (v) {
            setState(() {
              // Validate title field
              correctTitle = name.isNotEmpty;
            });
          },
        ),
      );
    }

    /// Description text field
    Widget descTextField() {
      return SizedBox(
        height: 160,
        child: MTextField(
          vPadding: 12,
          fontSize: 14,
          controller: _descController,
          inputType: TextInputType.text,
          directionality: TextDirection.rtl,
          textAlign: TextAlign.right,
          maxLines: 6,
          minLines: 6,
          maxLength: 250,
          radius: mSpadding,
        ),
      );
    }

    Widget actionBtn() {
      return Row(
        children: [
          // Update button (enabled only when title is valid)
          SizedBox(
            child: correctTitle
                ? MBtnLoading(
                    text: "ویرایش",
                    onPressed: () async {
                      // Save changes to team
                      if (name == currentTeam().name &&
                          desc == currentTeam().description) {
                        setState(() {
                          isEditting = false;
                        });
                        return;
                      }
                      final update = await TeamService.update(
                        isPublic: isPublic(),
                        team: widget.team,
                        name: name,
                        desc: desc,
                      );
                      Get.find<MainController>().addOrUpdateTeam(update);

                      setState(() {
                        team = update;
                        isEditting = false;
                      });
                    },
                    radius: mSradius,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  )
                : Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(mSradius),
                      color: ThemeHelper.secondBackground(context),
                    ),
                    child: Center(
                      child: MText(
                        text: "ویرایش",
                        color: ThemeHelper.mainText(context).withAlpha(80),
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 14),
          // Cancel button
          MBtn(
            color: ThemeHelper.mainText(context),
            text: "انصراف",
            onprossed: () {
              setState(() {
                isEditting = false;
              });
            },
            radius: mSradius,
            fontSize: 14,
            backgroundColor: ThemeHelper.secondBackground(context),
          ),
        ],
      );
    }

    return Column(
      children: [
        // Team name field
        titles("* نام تیم"),
        const SizedBox(height: 7),
        nameTextField(),
        const SizedBox(height: 12),
        // Description field
        titles("توضیحات"),
        const SizedBox(height: 7),
        descTextField(),
        const SizedBox(height: 12),
        // Action buttons
        actionBtn(),
        const SizedBox(height: 7),
      ],
    );
  }

  //visibility team
  Widget visibility() {
    /// Build visibility toggle section
    Widget toggleVisibility() {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CheckAccess.editTeam(widget.team.id)
              ? MBtnLoading(
                  onPressed: () async {
                    final update = await TeamService.update(
                      team: currentTeam(),
                      isPublic: !isPublic(),
                    );
                    Get.find<MainController>().addOrUpdateTeam(update);

                    setState(() {
                      team = update;
                    });
                  },
                  text: !isPublic() ? "خصوصی" : "عمومی",
                  backgroundColor: ThemeHelper.secondBackground(context),
                  radius: mSradius,
                  fontSize: 14,
                  color: ThemeHelper.mainText(context),
                  fontWeight: FontWeight.w400,
                )
              : Container(
                  height: 35,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(mSradius),
                    color: ThemeHelper.secondBackground(context).withAlpha(80),
                  ),
                  child: Center(
                    child: MText(text: !isPublic() ? "خصوصی" : "عمومی"),
                  ),
                ),
          titles("قابلیت مشاهده تیم"),
        ],
      );
    }

    /// Build visibility description based on current state
    Widget descVisibility() {
      return MText(
        text: !isPublic()
            ? "این فضای کاری خصوصی است. این فضا برای افراد خارج از تیم قابل مشاهده نیست."
            : "این فضای کاری عمومی است. برای هر کسی که لینک را داشته باشد قابل مشاهده است. فقط کسانی که به فضای کاری دعوت شده‌اند می‌توانند تابلوهای فضای کاری را اضافه و ویرایش کنند.",
        textAlign: TextAlign.justify,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Visibility toggle section
        toggleVisibility(),
        const SizedBox(height: 12),
        // Visibility description text
        descVisibility(),
      ],
    );
  }

  //delete btn
  Widget deleteTeam() {
    Widget deleteBtn() {
      return MBtn(
        text: "حذف تیم",
        onprossed: () async {
          await TeamService.delete(widget.team.id);
          Get.find<MainController>().removeTeam(widget.team.id);

          setState(() {
            widget.onChangedMenu(0);
          });
        },
        backgroundColor: Colors.redAccent,
        fontSize: 14,
        radius: mSradius,
      );
    }

    return Column(children: [deleteBtn()]);
  }
}
