import 'package:flow/screen/auth/login.dart';
import 'package:flow/service/auth.dart';
import 'package:flow/widget/common/button_loading.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/common/text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EmailPage extends StatefulWidget {
  final String? email;
  const EmailPage({super.key, this.email});

  @override
  State<EmailPage> createState() => _EmailPageState();
}

class _EmailPageState extends State<EmailPage> {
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
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Stack(
          children: [
            Center(child: _buildAppLogo()),
            Column(
              children: [
                // const SizedBox(height: 40),
                const SizedBox(height: 60),
                _buildWelcomeHeader(),
                const SizedBox(height: 5),
                _buildSubtitle(),
                const SizedBox(height: 18),
                _buildEmailField(),
                const SizedBox(height: 6),
                _buildLoginLink(),
              ],
            ),

            /// دکمه Sticky پایین
            Positioned(
              bottom: 45,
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
      text: "سلام،خوش آمدید!",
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

  /// ساخت لینک ورود برای کاربران موجود
  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        InkWell(
          onTap: _navigateToLogin,
          child: MText(
            text: " ورود ",
            color: Colors.blue,
            fontWeight: FontWeight.w500,
          ),
        ),
        MText(text: "آیا حساب کاربری دارید؟"),
      ],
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

    await Auth.sendCode(email, context);
  }

  /// بررسی اعتبار ایمیل
  bool _isValidEmail(String email) {
    return email.isNotEmpty && email.contains("@");
  }

  /// ناوبری به صفحه ورود
  void _navigateToLogin() {
    Get.to(() => LoginPage());
  }
}
