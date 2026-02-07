import 'dart:async';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class ResendCodeTimer extends StatefulWidget {
  final int duration; // مدت زمان تایمر به ثانیه
  final VoidCallback onResend; // تابعی که هنگام کلیک ارسال مجدد اجرا می‌شود
  final Color? activeColor;
  final Color? inactiveColor;
  final TextStyle? textStyle;
  final String resendText;
  final String countdownText;

  const ResendCodeTimer({
    super.key,
    required this.duration,
    required this.onResend,
    this.activeColor,
    this.inactiveColor,
    this.textStyle,
    this.resendText = "ارسال مجدد",
    this.countdownText = "ارسال مجدد کد تأیید در",
  });

  @override
  State<ResendCodeTimer> createState() => _ResendCodeTimerState();
}

class _ResendCodeTimerState extends State<ResendCodeTimer> {
  late int _secondsRemaining;
  bool _canResend = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  /// شروع شمارش معکوس تایمر
  void _startCountdown() {
    setState(() {
      _secondsRemaining = widget.duration;
      _canResend = false;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), _handleTimerTick);
  }

  /// مدیریت هر تیک تایمر
  void _handleTimerTick(Timer timer) {
    if (_secondsRemaining > 0) {
      setState(() {
        _secondsRemaining--;
      });
    } else {
      setState(() {
        _canResend = true;
      });
      _timer?.cancel();
    }
  }

  /// مدیریت کلیک روی دکمه ارسال مجدد
  void _handleResend() {
    if (_canResend) {
      widget.onResend();
      _startCountdown();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // نمایش تایمر یا دکمه ارسال مجدد
        _canResend ? _buildResendButton() : _buildCountdownText(),
      ],
    );
  }

  /// ساخت دکمه ارسال مجدد
  Widget _buildResendButton() {
    return InkWell(
      onTap: _handleResend,
      child: MText(text:widget.resendText, color: _buildActiveTextStyle()),
    );
  }

  /// ساخت متن شمارش معکوس
  Widget _buildCountdownText() {
    return MText(
     text:"${widget.countdownText} $_secondsRemaining ثانیه",
color: ThemeHelper.secondText(context).withAlpha(100),
fontSize: 11,
    );
  }

  /// ساخت استایل متن فعال (قابل کلیک)
  Color _buildActiveTextStyle() {
    return  widget.activeColor ?? Colors.blue;
    
  }

  /// ساخت استایل متن غیرفعال (تایمر)
  TextStyle _buildInactiveTextStyle() {
    return (widget.textStyle ?? const TextStyle()).copyWith(
      color: widget.inactiveColor ?? Colors.grey,
    );
  }
}
