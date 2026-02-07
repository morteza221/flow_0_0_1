import 'package:flow/config.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class MTextField extends StatefulWidget {
  final TextEditingController controller;
  final TextDirection directionality;
  final TextInputType inputType;
  final IconData? prefixIcon;
  final String hint;
  final String label;
  final double? radius;
  final double opacity;
  final double? fontSize;
  final double? padding;
  final double? vPadding;
  final Color? borderColor;
  final Color? textColor;
  final TextAlign? textAlign;
  final bool autofocus;
  final int? minLines;
  final int? maxLines;
  final int? maxLength;
  final bool obscureText;
  final bool showVisibilityToggle;
  final IconData? visibilityOnIcon;
  final IconData? visibilityOffIcon;
  final Color? visibilityIconColor;
  final TextInputAction? textInputAction;
  final Function(String)? onChanged;
  final Function(String)? onSubmitted;
  final VoidCallback? onEditingComplete; // ✅ اضافه شد
  final FocusNode? focusNode;

  const MTextField({
    super.key,
    required this.controller,
    this.inputType = TextInputType.text,
    this.hint = "",
    this.radius,
    this.borderColor,
    this.directionality = TextDirection.rtl,
    this.padding,
    this.label = "",
    this.textColor,
    this.textAlign,
    this.autofocus = true,
    this.minLines = 1,
    this.maxLines = 5,
    this.maxLength,
    this.obscureText = false,
    this.showVisibilityToggle = false,
    this.visibilityOnIcon,
    this.visibilityOffIcon,
    this.visibilityIconColor,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete, // ✅ اضافه شد
    this.prefixIcon,
    this.vPadding,
    this.fontSize = 16,
    this.focusNode,
    this.opacity = 1,
  });

  @override
  State<MTextField> createState() => MTextFieldState();
}

class MTextFieldState extends State<MTextField>
    with SingleTickerProviderStateMixin {
  AnimationController? _animationController;
  Animation<double>? _offsetAnimation;
  bool _isPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _initializeAnimation();
    _isPasswordVisible = !widget.obscureText;
  }

  void _initializeAnimation() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _offsetAnimation = Tween(begin: 0.0, end: 12.0)
        .chain(CurveTween(curve: Curves.elasticIn))
        .animate(_animationController!)
      ..addStatusListener(_handleAnimationStatus);
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _animationController!.reverse();
    }
  }

  @override
  void dispose() {
    _animationController?.dispose();
    super.dispose();
  }

  void shake() {
    _animationController!.forward(from: 0);
  }

  void _togglePasswordVisibility() {
    setState(() {
      _isPasswordVisible = !_isPasswordVisible;
    });
  }

  // 🎯 متد جدید برای بستن کیبورد
  // void _closeKeyboard() {
  //   FocusManager.instance.primaryFocus?.unfocus();
  // }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController!,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_offsetAnimation!.value, 0),
          child: child,
        );
      },
      child: Directionality(
        textDirection: widget.directionality,
        child: TextField(
          style: TextStyle(
            color: widget.textColor ?? ThemeHelper.mainText(context),
            fontFamily: "Shabnam",
            fontSize: widget.fontSize,
          ),
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          controller: widget.controller,
          keyboardType: widget.inputType,
          textAlign: widget.textAlign ?? TextAlign.right,
          minLines: widget.minLines,
          maxLines: widget.maxLines,
          maxLength: widget.maxLength,
          obscureText: widget.showVisibilityToggle
              ? !_isPasswordVisible
              : widget.obscureText,
          textInputAction: widget.textInputAction ?? TextInputAction.done, // ✅ done پیش‌فرض
          
          // 🎯 مدیریت کیبورد - سه راه برای بستن
          onEditingComplete: () {
            // _closeKeyboard();
            widget.onEditingComplete?.call();
          },
          
          onSubmitted: (value) {
            // ✅ اول کیبورد را ببند
            // _closeKeyboard();
            
            // ✅ سپس کال‌بک را اجرا کن
            if (widget.onSubmitted != null) {
              widget.onSubmitted!(value);
            }
          },
          
          onChanged: widget.onChanged,
          
          decoration: _buildInputDecoration(),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration() {
    return InputDecoration(
      prefixIcon: widget.prefixIcon != null
          ? Icon(widget.prefixIcon, color: ThemeHelper.icon(context))
          : null,
      suffixIcon: widget.showVisibilityToggle
          ? IconButton(
              icon: Icon(
                _isPasswordVisible
                    ? (widget.visibilityOffIcon ?? Icons.visibility_off)
                    : (widget.visibilityOnIcon ?? Icons.visibility),
                color: widget.visibilityIconColor ??
                    ThemeHelper.icon(context).withAlpha(120),
                size: 16,
              ),
              onPressed: _togglePasswordVisibility,
            )
          : null,
      contentPadding: EdgeInsets.symmetric(
        horizontal: widget.padding ?? mLpadding,
        vertical: widget.vPadding ?? (widget.minLines! > 1 ? 12 : 0),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(widget.radius ?? mMradius),
        ),
        borderSide: BorderSide(
          width: 1,
          color: widget.borderColor ?? ThemeHelper.border(context),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(widget.radius ?? mMradius),
        ),
        borderSide: BorderSide(
          width: 1,
          color: widget.borderColor ?? ThemeHelper.border(context),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(widget.radius ?? mMradius),
        ),
        borderSide: BorderSide(
          width: 1,
          color: widget.borderColor ?? ThemeHelper.border(context),
        ),
      ),
      hint: widget.hint.isNotEmpty
          ? Opacity(
              opacity: widget.opacity,
              child: MText(
                text: widget.hint,
                textAlign: widget.textAlign ?? TextAlign.left,
              ),
            )
          : null,
      label: widget.label.isNotEmpty
          ? MText(
              text: widget.label,
              textAlign: widget.textAlign ?? TextAlign.left,
            )
          : null,
      alignLabelWithHint: widget.minLines! > 1,
    );
  }
}