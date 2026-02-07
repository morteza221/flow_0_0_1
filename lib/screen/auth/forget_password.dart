import 'package:flow/service/reset_password_service.dart';
import 'package:flow/widget/common/button_loading.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/common/text_field.dart';
import 'package:flutter/material.dart';

class ForgetPasswordScreen extends StatefulWidget {
  final String? email;
  const ForgetPasswordScreen({super.key, this.email});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final GlobalKey<MTextFieldState> _shakeKey = GlobalKey<MTextFieldState>();

  // Getter برای دریافت ایمیل تمیز شده
  String get email => _emailController.text.trim();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(child: _buildAppLogo()),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(height: 45),
                  // عنوان صفحه
                  _buildWelcomeHeader(),
                  const SizedBox(height: 5),

                  // زیرعنوان
                  _buildSubtitle(),
                  const SizedBox(height: 18),

                  // فیلد ورودی ایمیل
                  _buildEmailField(),
                  const SizedBox(height: 6),

                  // لینک ورود برای کاربران موجود
                  // _buildLoginLink(),
                ],
              ),
            ),
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: _buildSubmitButton(),
            ),
          ],
        ),
      ),
    );
  }

  /// ساخت هدر خوشامدگویی
  Widget _buildWelcomeHeader() {
    return MText(
      text: "بازیابی رمز عبور",
      fontSize: 22,
      fontWeight: FontWeight.w700,
    );
  }

  /// ساخت زیرعنوان
  Widget _buildSubtitle() {
    return MText(text: "لطفا ایمیل خود را وارد کنید.");
  }

  /// ساخت فیلد ورودی ایمیل
  Widget _buildEmailField() {
    return SizedBox(
      height: 60,
      width: 345,
      child: MTextField(
        onSubmitted: (p0) async {
          await _validateAndSend();
        },
        directionality: TextDirection.ltr,
        textAlign: TextAlign.left,
        key: _shakeKey,
        inputType: TextInputType.emailAddress,
        controller: _emailController,
        label: "ایمیل",
      ),
    );
  }



  /// ساخت لوگو برنامه
  Widget _buildAppLogo() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Opacity(
        opacity: 0.3,
        child: Image.asset("assets/images/logo.png", width: 45, fit: BoxFit.cover),
      ),
    );
  }

  /// ساخت دکمه ارسال
  Widget _buildSubmitButton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 50,
          width: 345,
          child: MBtnLoading(onPressed: _validateAndSend, text: "تایید"),
        ),
      ],
    );
  }

  /// اعتبارسنجی و ارسال ایمیل
  Future<void> _validateAndSend() async {
    if (!_isValidEmail(email)) {
      _shakeKey.currentState!.shake();
      return;
    }
    await ResetPasswordService.sendCode(email, context);
  }

  /// بررسی اعتبار ایمیل
  bool _isValidEmail(String email) {
    return email.isNotEmpty && email.contains("@");
  }

}