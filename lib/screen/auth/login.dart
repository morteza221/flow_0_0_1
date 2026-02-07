import 'package:flow/screen/auth/email.dart';
import 'package:flow/screen/auth/forget_password.dart';
import 'package:flow/service/auth.dart';
import 'package:flow/widget/common/button_loading.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/common/text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<MTextFieldState> _usernameKey = GlobalKey<MTextFieldState>();
  final GlobalKey<MTextFieldState> _passwordKey = GlobalKey<MTextFieldState>();

  // Getter برای دریافت مقادیر تمیز شده
  String get username => _usernameController.text.trim();
  String get password => _passwordController.text.trim();

  final FocusNode _field1Focus = FocusNode();
  final FocusNode _field2Focus = FocusNode();
  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(child: _buildAppLogo()),
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(height: 45),
                // عنوان صفحه
                _buildWelcomeHeader(),
                const SizedBox(height: 5),
            
                // زیرعنوان
                _buildSubtitle(),
                const SizedBox(height: 18),
            
                // فیلد نام کاربری
                _buildUsernameField(),
                const SizedBox(height: 8),
            
                // فیلد رمز عبور
                _buildPasswordField(),
                const SizedBox(height: 8),
            
                // لینک‌های پایین
                _buildBottomLinks(),
              ],
            ),
            
            Positioned(bottom: 40,left: 0,right: 0,child: _buildLoginButton(),),
          ],
        ),
      ),
    );
  }

  /// ساخت هدر خوشامدگویی
  Widget _buildWelcomeHeader() {
    return MText(
      text: "سلام،خوش برگشتی!",
      fontSize: 22,
      fontWeight: FontWeight.w700,
    );
  }

  /// ساخت زیرعنوان
  Widget _buildSubtitle() {
    return MText(text: "لطفا نام کاربری و رمز عبور خود را وارد کنید.");
  }

  /// ساخت فیلد نام کاربری
  Widget _buildUsernameField() {
    return SizedBox(
      height: 60,
      width: 345,
      child: MTextField(
        onSubmitted: (p0) => FocusScope.of(context).requestFocus(_field2Focus),
        focusNode: _field1Focus,
        directionality: TextDirection.ltr,
        textAlign: TextAlign.left,
        key: _usernameKey,
        inputType: TextInputType.text,
        controller: _usernameController,
        label: "نام کاربری",
        // prefixIcon: Icons.person_outline,
      ),
    );
  }

  /// ساخت فیلد رمز عبور
  Widget _buildPasswordField() {
    return SizedBox(
      height: 60,
      width: 345,
      child: MTextField(
        focusNode: _field2Focus,

        directionality: TextDirection.ltr,
        textAlign: TextAlign.left,
        key: _passwordKey,
        inputType: TextInputType.visiblePassword,
        controller: _passwordController,
        label: "رمز عبور",
        obscureText: false,
        showVisibilityToggle: true,
        onSubmitted: (p0) => _validateAndLogin(),

        // prefixIcon: Icons.lock_outline,
      ),
    );
  }

  /// ساخت لینک‌های پایین صفحه
  Widget _buildBottomLinks() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // لینک فراموشی رمز عبور
        _buildForgotPasswordLink(),

        SizedBox(width: 120),
        // لینک ثبت نام
        _buildSignupLink(),
      ],
    );
  }

  /// ساخت لینک فراموشی رمز عبور
  Widget _buildForgotPasswordLink() {
    return InkWell(
      onTap: _navigateToForgotPassword,
      child: MText(
        text: "فراموشی رمز عبور",
        color: Colors.blue,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  /// ساخت لینک ثبت نام
  Widget _buildSignupLink() {
    return InkWell(
      onTap: _navigateToSignup,
      child: MText(
        text: "ثبت نام",
        color: Colors.blue,
        fontWeight: FontWeight.w500,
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

  /// ساخت دکمه ورود
  Widget _buildLoginButton() {
    return Row(mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 50,
          width: 345,
          child: MBtnLoading(onPressed: _validateAndLogin, text: "تایید"),
        ),
      ],
    );
  }

  /// اعتبارسنجی و ورود کاربر
  Future<void> _validateAndLogin() async {
    if (username.isEmpty) {
      _usernameKey.currentState!.shake();
      return;
    } else if (password.isEmpty) {
      _passwordKey.currentState!.shake();
      return;
    }
    await Auth.login(username, password, context);
  }

  /// ناوبری به صفحه فراموشی رمز عبور
  void _navigateToForgotPassword() {
    Get.to(()=>ForgetPasswordScreen());
  }

  /// ناوبری به صفحه ثبت نام
  void _navigateToSignup() {
    Get.to(() => EmailPage());
  }
}
