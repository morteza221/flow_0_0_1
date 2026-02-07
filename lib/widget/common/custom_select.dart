import 'package:flow/config.dart';
import 'package:flow/theme/dark_color.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class SelectOption {
  final String value;
  final String label;
  final String? description;
  final Widget? leading;
  final Widget? trailing;

  SelectOption({
    required this.value,
    required this.label,
    this.description,
    this.leading,
    this.trailing,
  });
}

class CustomSelect extends StatefulWidget {
  final List<SelectOption> options;
  final String? value;
  final String placeholder;
  final ValueChanged<String> onChanged;
  final bool isRTL;
  final bool showIcon;
  final double width;
  final double dropdownWidth;
  final double height;
  final EdgeInsetsGeometry padding;
  final Color borderColor;
  final Color focusedBorderColor;
  final Color? dropdownColor;
  final Color? textColor;
  final Color? placeholderColor;
  final Color? selectedItemColor;
  final Color? selectedTextColor;
  final Color? descriptionColor;
  final Color? iconColor;
  final Color? focusedIconColor;
  final double? borderRadius;
  final bool smartPositioning; // ویژگی جدید: موقعیت‌دهی هوشمند

  const CustomSelect({
    super.key,
    required this.options,
    this.value,
    this.placeholder = 'انتخاب کنید',
    required this.onChanged,
    this.isRTL = true,
    this.showIcon = true,
    this.width = 200,
    this.dropdownWidth = 300,
    this.height = 56,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.borderColor = const Color(0xFFE1E5E9),
    this.focusedBorderColor = const Color(0xFF007BFF),
    this.dropdownColor,
    this.textColor,
    this.placeholderColor,
    this.selectedItemColor,
    this.selectedTextColor,
    this.descriptionColor = Colors.grey,
    this.iconColor = Colors.grey,
    this.focusedIconColor = const Color(0xFF007BFF),
    this.borderRadius,
    this.smartPositioning = true, // فعال به طور پیش‌فرض
  });

  @override
  State<CustomSelect> createState() => _CustomSelectState();
}

class _CustomSelectState extends State<CustomSelect> {
  final GlobalKey _key = GlobalKey();
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;

  String get _selectedLabel {
    if (widget.value == null) return widget.placeholder;
    final selected = widget.options.firstWhere(
      (option) => option.value == widget.value,
      orElse: () => SelectOption(value: '', label: widget.placeholder),
    );
    return selected.label;
  }

  void _toggleDropdown() {
    if (_isOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    final renderBox = _key.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    // محاسبه ارتفاع مورد نیاز برای منو
    const double itemHeight = 48.0;
    final double dropdownHeight = (widget.options.length * itemHeight).clamp(
      0.0,
      200.0,
    );

    double topPosition;
    bool openUpwards = false;

    if (widget.smartPositioning) {
      // محاسبه موقعیت هوشمند
      final spaceBelow = screenHeight - offset.dy - size.height - 8;
      final spaceAbove = offset.dy - 8;

      final canOpenDown = spaceBelow >= dropdownHeight;
      final canOpenUp = spaceAbove >= dropdownHeight;

      if (canOpenDown) {
        // باز کردن به سمت پایین
        topPosition = offset.dy + size.height + 4;
      } else if (canOpenUp) {
        // باز کردن به سمت بالا
        topPosition = offset.dy - dropdownHeight+4 ;
        openUpwards = true;
      } else {
        // اگر هیچ کدام ممکن نبود، به سمت پایین با اسکرول
        topPosition = offset.dy + size.height + 4;
      }
    } else {
      // حالت قدیمی: همیشه به پایین
      topPosition = offset.dy + size.height + 4;
    }

    // محاسبه موقعیت افقی (مرکز)
    final leftPosition = offset.dx - (widget.dropdownWidth - size.width) / 2;

    // اطمینان از خارج نشدن از صفحه
    final adjustedLeftPosition = leftPosition.clamp(
      8.0,
      screenWidth - widget.dropdownWidth - 8,
    );

    _overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          // پس زمینه شفاف برای تشخیص کلیک خارج
          Positioned.fill(
            child: GestureDetector(
              onTap: _closeDropdown,
              behavior: HitTestBehavior.translucent,
              child: Container(color: Colors.transparent),
            ),
          ),
          // منوی dropdown
          Positioned(
            left: adjustedLeftPosition,
            top: topPosition,
            width: widget.dropdownWidth,
            child: _buildDropdownMenu(openUpwards),
          ),
        ],
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isOpen = true);
  }

  void _closeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    setState(() => _isOpen = false);
  }

  void _selectOption(SelectOption option) {
    widget.onChanged(option.value);
    _closeDropdown();
  }

  Widget _buildOptionRow(SelectOption option, bool isSelected) {
    return Directionality(
      textDirection: widget.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (option.leading != null) ...[
            Padding(
              padding: EdgeInsets.only(top: option.description != null ? 2 : 0),
              child: option.leading!,
            ),
            SizedBox(width: 12),
          ],

          Expanded(
            child: Column(
              crossAxisAlignment: widget.isRTL
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.end,
              children: [
                MText(
                  text: option.label,
                  color: isSelected
                      ? (widget.selectedTextColor ?? darkColors.mainText)
                      : (widget.textColor ?? ThemeHelper.mainText(context)),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  textAlign: widget.isRTL ? TextAlign.right : TextAlign.left,
                  overflow: TextOverflow.ellipsis,
                ),

                if (option.description != null) ...[
                  SizedBox(height: 2),
                  MText(
                    text: option.description!,
                    color: isSelected
                        ? (widget.selectedTextColor ?? Colors.white).withAlpha(
                            180,
                          )
                        : (widget.descriptionColor ?? Colors.grey),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    textAlign: widget.isRTL ? TextAlign.right : TextAlign.left,
                  ),
                ],
              ],
            ),
          ),

          if (option.trailing != null) ...[
            SizedBox(width: 8),
            option.trailing!,
          ],
        ],
      ),
    );
  }

  Widget _buildDropdownMenu(bool openUpwards) {
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(widget.borderRadius ?? mSradius),
      color: widget.dropdownColor ?? ThemeHelper.mainBackground(context),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: 200,
          minWidth: widget.dropdownWidth,
        ),
        child: ListView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          reverse: openUpwards, // معکوس کردن لیست اگر به بالا باز شود
          physics: const ClampingScrollPhysics(),
          itemCount: widget.options.length,
          itemBuilder: (context, index) {
            // اگر به بالا باز شود، آیتم‌ها را معکوس می‌کنیم
            final optionIndex = openUpwards
                ? widget.options.length - 1 - index
                : index;
            final option = widget.options[optionIndex];
            final isSelected = widget.value == option.value;

            return InkWell(
              borderRadius: BorderRadius.circular(mSradius - 3),
              onTap: () => _selectOption(option),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (widget.selectedItemColor ??
                            ThemeHelper.mainBrand(context))
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(mSradius - 3),
                ),
                child: _buildOptionRow(option, isSelected),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentTextColor = widget.value == null
        ? (widget.placeholderColor ?? ThemeHelper.secondText(context))
        : (widget.textColor ?? ThemeHelper.mainText(context));

    return Directionality(
      textDirection: widget.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: GestureDetector(
        onTap: _toggleDropdown,
        child: Container(
          key: _key,
          width: widget.width,
          height: widget.height,
          padding: widget.padding,
          decoration: BoxDecoration(
            border: Border.all(
              color: _isOpen ? widget.focusedBorderColor : widget.borderColor,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(
              widget.borderRadius ?? mSradius,
            ),
            color: ThemeHelper.mainBackground(context),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: widget.showIcon
                    ? MText(
                        text: _selectedLabel,
                        textAlign: widget.isRTL
                            ? TextAlign.right
                            : TextAlign.left,
                        color: currentTextColor,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                    : Center(
                        child: MText(
                          text: _selectedLabel,
                          textAlign: widget.isRTL
                              ? TextAlign.right
                              : TextAlign.left,
                          color: currentTextColor,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
              ),
              if (widget.showIcon)
                Icon(
                  Icons.arrow_drop_down,
                  color: _isOpen ? widget.focusedIconColor : widget.iconColor,
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // @override
  // void dispose() {
  //   _closeDropdown();
  //   super.dispose();
  // }
}
