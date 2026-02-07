import 'package:flow/service/reset_password_service.dart';
import 'package:flow/widget/common/button_loading.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/common/text_field.dart';
import 'package:flutter/material.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;
  const ResetPasswordScreen({super.key, required this.email});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _passwordCController = TextEditingController();

  final GlobalKey<MTextFieldState> _passwordKey = GlobalKey<MTextFieldState>();
  final GlobalKey<MTextFieldState> _passwordCKey = GlobalKey<MTextFieldState>();

  // Getter برای دریافت مقادیر تمیز شده
  String get password => _passwordController.text.trim();
  String get passwordC => _passwordCController.text.trim();

  bool showPassword = false;
  @override
  void dispose() {
    _passwordController.dispose();
    _passwordCController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Container(
                constraints: BoxConstraints(maxWidth: 345),
                child: Column(
                  children: [
                    const SizedBox(height: 45),
                    _buildWelcomeHeader(),
                    const SizedBox(height: 5),

                    // زیرعنوان
                    _buildSubtitle(),
                    const SizedBox(height: 12),

                    _buildPasswordField(),
                    const SizedBox(height: 14),

                    _buildPasswordConfirmationField(),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ), // دکمه ثبت نام
            Positioned(
              bottom: 45,
              left: 0,
              right: 0,
              child: _buildSignupButton(),
            ),
          ],
        ),
      ),
    );
  }



  /// ساخت هدر خوشامدگویی
  Widget _buildWelcomeHeader() {
    return MText(
      text: "رمز عبور جدید",
      fontSize: 20,
      fontWeight: FontWeight.w500,
    );
  }

  /// ساخت زیرعنوان
  Widget _buildSubtitle() {
    return MText(
      text: "لطفا رمز عبور خود را وارد کنید.",
      textAlign: TextAlign.center,
    );
  }


  /// ساخت فیلد رمز عبور
  Widget _buildPasswordField() {
    return SizedBox(
      height: 50,
      width: 345,
      child: MTextField(
      
        key: _passwordKey,
        directionality: TextDirection.rtl,
        textAlign: TextAlign.right,
        inputType: TextInputType.visiblePassword,
        controller: _passwordController,
        label: "رمز عبور",
        obscureText: false, // رمز پیش‌فرض مخفی
        showVisibilityToggle: true,
        onSubmitted: (v) {
          
        },
      ),
    );
  }

  /// ساخت فیلد تأیید رمز عبور
  Widget _buildPasswordConfirmationField() {
    return SizedBox(
      height: 50,
      width: 345,
      child: MTextField(
        key: _passwordCKey,
        directionality: TextDirection.rtl,
        textAlign: TextAlign.right,
        inputType: TextInputType.visiblePassword,
        controller: _passwordCController,
        label: "تایید رمز عبور",
        // hint: "Re-enter your password",
        obscureText: false, // رمز پیش‌فرض مخفی
        showVisibilityToggle: true,
      ),
    );
  }

  /// ساخت دکمه ثبت نام
  Widget _buildSignupButton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 50,
          width: 345,
          child: MBtnLoading(onPressed: _validateAndSignup, text: "تایید"),
        ),
      ],
    );
  }

  /// اعتبارسنجی و ثبت نام کاربر
  Future<void> _validateAndSignup() async {
    if (!_isValidPassword(password)) {
      _passwordKey.currentState?.shake();
      return;
    } else if (!_isPasswordMatch(password, passwordC)) {
      _passwordCKey.currentState?.shake();
      return;
    }

    await ResetPasswordService.reset(
      widget.email,

      password,
      passwordC,
      context,
    );
  }

  /// بررسی اعتبار رمز عبور
  bool _isValidPassword(String password) {
    return password.isNotEmpty && password.length >= 6;
  }

  /// بررسی تطابق رمزهای عبور
  bool _isPasswordMatch(String password, String confirmation) {
    return password == confirmation;
  }

}
