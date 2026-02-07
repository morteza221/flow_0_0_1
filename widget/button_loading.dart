import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class MBtnLoading extends StatefulWidget {
  final Future<void> Function() onPressed;
  final Color? backgroundColor;
  final double radius;
  final double fontSize;
  final FontWeight fontWeight;
  final Color color;
  final String text;
  final bool enabled;

  /// دکمه با قابلیت نمایش حالت در حال بارگذاری
  /// 
  /// [onPressed] تابع async که هنگام کلیک اجرا می‌شود
  /// [text] متن نمایشی روی دکمه (پیش‌فرض: "Next")
  /// [backgroundColor] رنگ پس‌زمینه دکمه (پیش‌فرض: سبز #4CAF50)
  /// [color] رنگ متن دکمه (پیش‌فرض: سفید)
  /// [radius] شعاع گوشه‌های دکمه (پیش‌فرض: 15)
  /// [enabled] وضعیت فعال/غیرفعال بودن دکمه (پیش‌فرض: true)
  const MBtnLoading({
    super.key,
    required this.onPressed,
    this.text = "Next",
    this.fontWeight =FontWeight.w500 ,
    this.backgroundColor ,
    this.color = Colors.white,
    this.radius = 15,
    this.enabled = true,  this.fontSize=18,
  });

  @override
  State<MBtnLoading> createState() => _MBtnLoadingState();
}

class _MBtnLoadingState extends State<MBtnLoading> {
  bool loading = false;

  /// مدیریت کلیک روی دکمه
  Future<void> _handlePressed() async {
    // اگر در حال بارگذاری هستیم یا دکمه غیرفعال است، کاری نکن
    if (loading || !widget.enabled) return;

    setState(() => loading = true);
    
    try {
      await widget.onPressed();
    } catch (error) {
      // در صورت خطا، حالت بارگذاری را متوقف کن
      // می‌توانید اینجا خطا را handle کنید
    } finally {
      // در هر صورت (موفق یا خطا) حالت بارگذاری را غیرفعال کن
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Color finalBg=widget.backgroundColor??ThemeHelper.mainBrand(context);
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        // شکل دکمه با گوشه‌های گرد
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(widget.radius),
        ),
        // رنگ پس‌زمینه دکمه
        backgroundColor: finalBg,
        // رنگ پس‌زمینه هنگام غیرفعال بودن
        disabledBackgroundColor: finalBg.withAlpha(5),
      ),
      // غیرفعال کردن دکمه هنگام بارگذاری یا زمانی که enabled=false
      onPressed: (loading || !widget.enabled) ? null : _handlePressed,
      child: loading
          // نمایش indicator بارگذاری
          ? SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                // رنگ indicator مطابق با رنگ متن
                valueColor: AlwaysStoppedAnimation<Color>(widget.color),
              ),
            )
          // نمایش متن دکمه
          : MText(
              text: widget.text,
              color: widget.color,
              fontSize: widget.fontSize,
              fontWeight: widget.fontWeight,
            ),
    );
  }
}