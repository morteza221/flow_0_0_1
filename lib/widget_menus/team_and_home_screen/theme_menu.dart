import 'package:flow/config.dart';
import 'package:flow/theme/theme.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CheckboxGroupWithImages extends StatefulWidget {
  final double screenWidth;
  final List<CheckboxItem> items;
  final Function(int) onSelectionChanged;

  const CheckboxGroupWithImages({
    super.key,
    required this.items,
    required this.onSelectionChanged,
    required this.screenWidth,
  });

  @override
  State<CheckboxGroupWithImages> createState() =>
      _CheckboxGroupWithImagesState();
}

class _CheckboxGroupWithImagesState extends State<CheckboxGroupWithImages> {
  int? isSelected;
  int? ishover;
  @override
  void initState() {
    super.initState();
    _updateSelection();
  }

  void _updateSelection() {
    final themeMode = Get.find<ThemeController>().themeMode.value;

    if (themeMode == ThemeMode.light) {
      isSelected = 0;
    } else if (themeMode == ThemeMode.dark) {
      isSelected = 1;
    } else if (themeMode == ThemeMode.system) {
      isSelected = 2;
    }
  }

  double? marginL() {
    if (widget.screenWidth > 305 && widget.screenWidth < 542) {
      return widget.screenWidth - 233;
    }
    if (widget.screenWidth > 542) {
      return 308;
    }
    return 72;
  }

  @override
  Widget build(BuildContext context) {
    return StyleMenu(
      mainAxisAlignment: MainAxisAlignment.start,
      marginT: 200,
      marginL: marginL(),
      marginR: 0,
      height: 228,
      width: 232,
      hpadding: 0,
      column: ListView.builder(
        itemCount: widget.items.length,
        itemBuilder: (context, index) {
          final data = widget.items[index];
          return _buildCheckboxItem(data, index);
        },
      ),
    );
  }

  Widget _buildCheckboxItem(CheckboxItem item, index) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: InkWell(
        onHover: (v) {
          setState(() {
            ishover = index;
          });
        },
        onTap: () {
          setState(() {
            isSelected = index;
            widget.onSelectionChanged(index);
            _updateSelection();
          });
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: isSelected == index
                ? const Color(0xFF0052CC).withAlpha(50)
                : null,
            border: Border(
              right: BorderSide(
                width: 2,
                color: isSelected == index || ishover == index
                    ? ThemeHelper.mainBrand(context)
                    : Colors.transparent,
              ),
            ),
          ),
          child: Row(
            children: [
              // چک‌باکس
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected == index
                        ? const Color(0xFF0052CC)
                        : const Color(0xFF7A869A),
                    width: 2,
                  ),
                ),
                child: isSelected == index
                    ? Padding(
                        padding: const EdgeInsets.all(2),
                        child: Container(
                          height: 5,
                          width: 5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: ThemeHelper.mainBrand(context),
                          ),
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),

              // تصویر
              Container(
                width: item.imageWidth,
                height: item.imageHeight,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(mSradius),
                  image: DecorationImage(
                    image: AssetImage(item.imageAsset),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // متن
              MText(
                text: item.text,
                fontSize: 16,
                color: isSelected == index
                    ? ThemeHelper.mainBrand(context)
                    : ThemeHelper.mainText(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CheckboxItem {
  final String value;
  final String text;
  final String imageAsset;
  final double imageWidth;
  final double imageHeight;

  CheckboxItem({
    required this.value,
    required this.text,
    required this.imageAsset,
    this.imageWidth = 64,
    this.imageHeight = 48,
  });
}
