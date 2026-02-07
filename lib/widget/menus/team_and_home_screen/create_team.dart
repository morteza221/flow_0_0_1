import 'package:flow/config.dart';
import 'package:flow/service/team.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/widget/common/scrollbar_side.dart';
import 'package:flow/widget/menus/common/header_menus.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flow/widget/common/btn.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/common/text_field.dart';
import 'package:flutter/material.dart';

class CreateTeam extends StatefulWidget {
  final Function(int) onChangedMenu;

  const CreateTeam({super.key, required this.onChangedMenu});

  @override
  State<CreateTeam> createState() => _CreateTeamState();
}

class _CreateTeamState extends State<CreateTeam> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  String get name => _nameController.text.trim();
  String get desc => _descController.text.trim();
  bool correctTitle = false;

  @override
  dispose() {
    super.dispose();
    _nameController.clear();
    _descController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: StyleMenu(
        marginT: 0,
        height: 675,
        hpadding: 0,
        column: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: HeaderMenus(
                close: () => widget.onChangedMenu(0),
                title: "افزودن تیم",
              ),
            ),
            Expanded(
              child: MScrollBar(
                verticalThickness: 8,
                child: Padding(
                  padding: const EdgeInsets.only(left: 20.0, right: 16),
                  child: Column(
                    children: [
                      previewBg(),
                      SizedBox(height: 12),
              
                      titles(
                        "بیایید یک فضای کاری بسازیم",
                        mainAxisAlignment: MainAxisAlignment.center,
                      ),
                      SizedBox(height: 5),
              
                      leadText(),
                      SizedBox(height: 18),
              
                      titles("نام گروه"),
                      SizedBox(height: 4),
                      nameTextField(),
                      SizedBox(height: 4),
                      leadnameTitle(),
                      SizedBox(height: 12),
              
                      titles("توضیحات"),
                      SizedBox(height: 4),
                      descTextField(),
                      descText(),
                      SizedBox(height: 12),
              
                      createTeamBtn(),
                      SizedBox(height: 7),

                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  //title widgets
  Widget titles(
    String title, {
    MainAxisAlignment mainAxisAlignment = MainAxisAlignment.end,
  }) {
    return Row(
      mainAxisAlignment: mainAxisAlignment,
      children: [MText(text: title, fontSize: 15, fontWeight: FontWeight.w400)],
    );
  }

  //lead text for create teams titr
  Widget leadText() {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: MText(
        text:
            "با آسان‌تر کردن دسترسی همه به تابلوها در یک مکان، بهره‌وری خود را افزایش دهید.",
        textAlign: TextAlign.center,
      ),
    );
  }

  //background board selected
  Widget previewBg() {
    return Center(
      child: SizedBox(
        height: 165,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(mSradius),
          child: Image.asset("assets/images/teamphotos.jpg"),
        ),
      ),
    );
  }

  //title textfield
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
            if (name.isNotEmpty) {
              correctTitle = true;
            } else {
              correctTitle = false;
            }
          });
        },
      ),
    );
  }

  //required title text
  Widget leadnameTitle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        MText(
          text: ".این نام شرکت، تیم یا سازمان شماست",
          textAlign: TextAlign.right,
          fontSize: 12,
        ),
      ],
    );
  }

  //description textfield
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

  //text lead description
  Widget descText() {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: MText(
        text:
            "با چند کلمه در مورد فضای کاری خود، اعضای خود را با خود همراه کنید.",
        textAlign: TextAlign.justify,
      ),
    );
  }

  // create btn
  Widget createTeamBtn() {
    return SizedBox(
      height: 32,
      width: double.infinity,
      child: correctTitle
          ? MBtn(
              text: "ایجاد کنید",
              onprossed: () async {
                final newTeam = await TeamService.create(name, desc, "0");
                MainController().addOrUpdateTeam(newTeam);
                widget.onChangedMenu(0);
              },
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
}
