import 'package:flutter/material.dart';

class KeyboardManager extends StatefulWidget {
  final Widget child;
  final bool enableBackButtonHandling;
  final VoidCallback? onBackPressed;

  const KeyboardManager({
    super.key,
    required this.child,
    this.enableBackButtonHandling = true,
    this.onBackPressed,
  });

  @override
  State<KeyboardManager> createState() => _KeyboardManagerState();
}

class _KeyboardManagerState extends State<KeyboardManager> {
  
  void _closeKeyboard() {
    // ✅ فقط از FocusManager استفاده کن، SystemChannels نه
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: widget.enableBackButtonHandling
          ? () async {
              // اگر کیبورد بازه، اول ببندش
              if (FocusManager.instance.primaryFocus?.hasFocus ?? false) {
                _closeKeyboard();
                return false; // جلوگیری از خروج
              }
              
              // اگر callback مشخص شده، اجراش کن
              if (widget.onBackPressed != null) {
                widget.onBackPressed!();
                return false; // ما خودمون هندل کردیم
              }
              
              return true; // اجازه خروج بده
            }
          : null,
      child: GestureDetector(
        onTap: _closeKeyboard,
        behavior: HitTestBehavior.opaque,
        child: widget.child,
      ),
    );
  }
}