import 'package:flow/screen/auth/login.dart';
import 'package:flow/service/auth.dart';
import 'package:flow/widget/common/button_loading.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/common/text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignupPage extends StatefulWidget {
  final String email;
  const SignupPage({super.key, required this.email});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _passwordCController = TextEditingController();

  final GlobalKey<MTextFieldState> _nameKey = GlobalKey<MTextFieldState>();
  final GlobalKey<MTextFieldState> _usernameKey = GlobalKey<MTextFieldState>();
  final GlobalKey<MTextFieldState> _passwordKey = GlobalKey<MTextFieldState>();
  final GlobalKey<MTextFieldState> _passwordCKey = GlobalKey<MTextFieldState>();

  // Getter برای دریافت مقادیر تمیز شده
  String get name => _nameController.text.trim();
  String get username => _usernameController.text.trim();
  String get password => _passwordController.text.trim();
  String get passwordC => _passwordCController.text.trim();

  bool showPassword = false;
  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _passwordCController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Container(constraints: BoxConstraints(maxWidth: 345),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // عنوان صفحه
                  _buildWelcomeHeader(),
                  const SizedBox(height: 5),
              
                  // زیرعنوان
                  _buildSubtitle(),
                  const SizedBox(height: 12),
              
                  // نمایش ایمیل کاربر
                  // _buildEmailDisplay(),
                  // const SizedBox(height: 18),
              
                  // فیلدهای ثبت نام
                  _buildNameField(),
                  const SizedBox(height: 14),
              
                  _buildUsernameField(),
                  const SizedBox(height: 4),
                  _buildSubUsername(),
                  const SizedBox(height: 14),
              
                  _buildPasswordField(),
                  const SizedBox(height: 14),
              
                  _buildPasswordConfirmationField(),
                  const SizedBox(height: 14),
              
                  // لینک ورود
                  _buildLoginLink(),
                  const SizedBox(height: 45),
              
                  // لوگو
                  _buildAppLogo(),
                  const SizedBox(height: 100),
              
                  // دکمه ثبت نام
                  _buildSignupButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// ساخت هدر خوشامدگویی
  Widget _buildWelcomeHeader() {
    return MText(
      text: "نمایه خود را تکمیل کنید",
      fontSize: 20,
      fontWeight: FontWeight.w500,
    );
  }

  /// ساخت زیرعنوان
  Widget _buildSubtitle() {
    return MText(
      text: "لطفا اطلاعات خود را برای ایجاد حساب کاربری وارد کنید.",
      textAlign: TextAlign.center,
    );
  }

  /// ساخت نمایش ایمیل
  Widget _buildEmailDisplay() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100.withAlpha(50),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.email_outlined, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          MText(text: widget.email, fontWeight: FontWeight.w500),
        ],
      ),
    );
  }

  /// ساخت فیلد نام
  Widget _buildNameField() {
    return SizedBox(
      height: 50,
      width: 345,
      child: MTextField(
        directionality: TextDirection.rtl,
        textAlign: TextAlign.right,
        key: _nameKey,
        inputType: TextInputType.name,
        controller: _nameController,
        label: "نام",
        // prefixIcon: Icons.person_outline,
      ),
    );
  }

  /// ساخت فیلد نام کاربری
  Widget _buildUsernameField() {
    return SizedBox(
      height: 50,
      width: 345,
      child: MTextField(
        directionality: TextDirection.rtl,
        textAlign: TextAlign.right,
        key: _usernameKey,
        inputType: TextInputType.text,
        controller: _usernameController,
        label: "نام کاربری",
        // hint: "Choose a username",
        // prefixIcon: Icons.alternate_email_outlined,
      ),
    );
  }

  /// ساخت زیرعنوان
  Widget _buildSubUsername() {
    return Row(mainAxisAlignment: MainAxisAlignment.end,
      children: [
        MText(
          text: "نام کاربری حداقل باید شامل 5 کارکتر باشد",
          textAlign: TextAlign.right,
          fontSize: 12,
          color: Colors.red,
        ),
      ],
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

  /// ساخت لینک ورود
  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        InkWell(
          onTap: _navigateToLogin,
          child: MText(
            text: "  ورود ",
            color: Colors.blue,
            fontWeight: FontWeight.w500,
          ),
        ),
        MText(text: "قبلاً حساب کاربری دارید؟ "),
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

  /// ساخت دکمه ثبت نام
  Widget _buildSignupButton() {
    return SizedBox(
      height: 50,
      width: 345,
      child: MBtnLoading(onPressed: _validateAndSignup, text: "ایجاد حساب"),
    );
  }

  /// اعتبارسنجی و ثبت نام کاربر
  Future<void> _validateAndSignup() async {
    if (!_isValidName(name)) {
      _nameKey.currentState?.shake();
      return;
    } else if (!_isValidUsername(username)) {
      _usernameKey.currentState?.shake();
      return;
    } else if (!_isValidPassword(password)) {
      _passwordKey.currentState?.shake();
      return;
    } else if (!_isPasswordMatch(password, passwordC)) {
      _passwordCKey.currentState?.shake();
      return;
    }

    await Auth.signup(
      widget.email,
      name,
      username,
      password,
      passwordC,
      context,
    );
  }

  /// بررسی اعتبار نام
  bool _isValidName(String name) {
    return name.isNotEmpty;
  }

  /// بررسی اعتبار نام کاربری
  bool _isValidUsername(String username) {
    return username.isNotEmpty && name.length >= 5;
  }

  /// بررسی اعتبار رمز عبور
  bool _isValidPassword(String password) {
    return password.isNotEmpty && password.length >= 6;
  }

  /// بررسی تطابق رمزهای عبور
  bool _isPasswordMatch(String password, String confirmation) {
    return password == confirmation;
  }

  /// ناوبری به صفحه ورود
  void _navigateToLogin() {
    Get.offAll(() => LoginPage());
  }
}
