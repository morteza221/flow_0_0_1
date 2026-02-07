import 'package:flow/config.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/common/icon.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class TemplatesSection extends StatefulWidget {
  final Function(bool) onChanged;
  const TemplatesSection({super.key, required this.onChanged});

  @override
  State<TemplatesSection> createState() => _TemplatesSectionState();
}

class _TemplatesSectionState extends State<TemplatesSection> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            MIcon(
              icon: _isExpanded ? Icons.expand_less : Icons.expand_more,
              ontap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                  widget.onChanged(_isExpanded);
                });
              },
            ),
            MText(text: "قالب های برتر"),
            
          ],
        ),
SizedBox(height: 7,),
        // Templates Grid
        if (_isExpanded)
          SizedBox(
            height: 450,
            child: GridView.builder(
              shrinkWrap: true,
              physics: const AlwaysScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 1,
                crossAxisSpacing: 0,
                mainAxisSpacing: 0,
                childAspectRatio: 6,
              ),
              itemCount: _templates.length,
              itemBuilder: (context, index) {
                final template = _templates[index];
                return _buildTemplateCard(template);
              },
            ),
          ),
      ],
    );
  }

  Widget _buildTemplateCard(template) {
    return Container(
      height: 40,
      margin: EdgeInsets.only(top: 5),
      child: InkWell(hoverColor: ThemeHelper.hover(context),
        onTap: () {
          // Handle template selection
        },
        borderRadius: BorderRadius.circular(mSradius),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Background Image
              Container(
                width: 40,
                margin: EdgeInsets.all(5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(mSradius - 4),
                  image: DecorationImage(
                    image: NetworkImage(template.imageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              // Title
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                alignment: Alignment.centerRight,
                child: MText(
                  text: template.title,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Template {
  final String title;
  final String imageUrl;

  Template({required this.title, required this.imageUrl});
}

final List<Template> _templates = [
  Template(
    title: "دستور جلسه تک نفره",
    imageUrl:
        "https://trello-backgrounds.s3.amazonaws.com/SharedBackground/480x320/350dda08d977f92d756f3d9ec111ea66/photo-1521495084171-3ad639e3d525.jpg",
  ),
  Template(
    title: "الگوی تخته چابک | فلو",
    imageUrl:
        "https://trello-backgrounds.s3.amazonaws.com/53baf533e697a982248cd73f/480x480/96406688eb291c869064290cfb9b0c80/shutterstock_134707556.jpg",
  ),
  Template(
    title: "بررسی اجمالی شرکت",
    imageUrl:
        "https://trello-backgrounds.s3.amazonaws.com/SharedBackground/480x320/4315f9a5b3c78f696d170e9b626a44d6/e2d2752f.jpg",
  ),
  Template(
    title: "طراحی Huddle",
    imageUrl:
        "https://trello-backgrounds.s3.amazonaws.com/SharedBackground/320x480/ff001cf6d3206de96d324c4a3646f844/photo-1500462918059-b1a0cb512f1d.jpg",
  ),
  Template(
    title: "به الگوی استراتژی بازار بروید",
    imageUrl:
        "https://trello-backgrounds.s3.amazonaws.com/5755843411a2cd8c83067c03/480x320/cf2d1e29e8e3a4857a5f58f500fb464c/ian-dooley-407846-unsplash.jpg",
  ),
  Template(
    title: "قالب کانبان",
    imageUrl:
        "https://trello-backgrounds.s3.amazonaws.com/SharedBackground/480x322/47f09f0e3910259568294477d0bdedac/photo-1576502200916-3808e07386a5.jpg",
  ),
  Template(
    title: "سیستم بهره‌وری شخصی Mise-En-Place",
    imageUrl:
        "https://trello-backgrounds.s3.amazonaws.com/SharedBackground/480x320/963ddbe30ac0e2ab51ed5ed7403a5143/photo-1523266092241-0077129f31fe.jpg",
  ),
  Template(
    title: "مدیریت پروژه",
    imageUrl:
        "https://trello-backgrounds.s3.amazonaws.com/SharedBackground/480x336/24baa6609b89fb8eb0cc0aceb70eaf36/photo-1557682250-33bd709cbe85.jpg",
  ),
  Template(
    title: "جلسات تیم از راه دور",
    imageUrl:
        "https://trello-backgrounds.s3.amazonaws.com/SharedBackground/480x480/1849a4a0cc47bd7f5c6e08a06cf3affa/photo-1516553174826-d05833723cd4.jpg",
  ),
  Template(
    title: "تخته پروژه ساده",
    imageUrl:
        "https://trello-backgrounds.s3.amazonaws.com/SharedBackground/480x270/efea59b89ada0934c5256715fb180bd9/photo-1463107971871-fbac9ddb920f.jpg",
  ),
  Template(
    title: "تدریس: برنامه‌ریزی هفتگی",
    imageUrl:
        "https://trello-backgrounds.s3.amazonaws.com/575584dacedaafdf0d8660c2/480x272/02a67bbc2d5b879d912dad85eb5f3a05/asset_3.png",
  ),
];
