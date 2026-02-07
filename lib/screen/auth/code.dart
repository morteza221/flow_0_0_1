import 'package:flow/service/auth.dart';
import 'package:flow/service/reset_password_service.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/common/button_loading.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/common/text_field.dart';
import 'package:flow/widget/common/timer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CodePage extends StatefulWidget {
  final bool isResetPassword;
  final String email;
  const CodePage({super.key, required this.email,required this.isResetPassword});

  @override
  State<CodePage> createState() => _CodePageState();
}

class _CodePageState extends State<CodePage> {
  // کنترلرها و کلیدهای مربوط به فیلد کد
  final TextEditingController _codeController = TextEditingController();
  final GlobalKey<MTextFieldState> _codeKey = GlobalKey<MTextFieldState>();

  // getter برای دسترسی آسان به کد تمیز شده
  String get code => _codeController.text.trim();

  @override
  void dispose() {
    // آزاد کردن منابع
    _codeController.dispose();
    super.dispose();
  }

  /// بررسی اعتبار کد و ارسال برای ثبت‌نام
  Future<void> _check() async {
    // اعتبارسنجی فیلد خالی
    if (code.isEmpty) {
      _codeKey.currentState!.shake();
      return;
    }

    try {
      !widget.isResetPassword
          ? await Auth.register(code, widget.email, context)
          : await ResetPasswordService.register(code, widget.email, context);
    } catch (e) {
      // مدیریت خطاهای احتمالی
      _showError('تأیید ناموفق بود. لطفاً دوباره امتحان کنید.');
    }
  }

  /// نمایش خطا به کاربر
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(child: _buildLogo()),
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(height: 45),

                // هدر صفحه
                _buildHeader(),
                const SizedBox(height: 18),

                // فیلد ورود کد
                _buildCodeField(),
                const SizedBox(height: 6),

                // بخش ارسال مجدد کد
                _buildResendSection(),
              ],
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



  /// هدر صفحه شامل عنوان و ایمیل
  Widget _buildHeader() {
    return Column(
      children: [
        MText(text: "کد تایید", fontSize: 22, fontWeight: FontWeight.w700),
        const SizedBox(height: 5),
        MText(text: "کد تایید برای شما ایمیل شد"),
        const SizedBox(height: 5),
        GestureDetector(
          onTap: () {
            Get.back();
          },
          child: MText(
            text: widget.email,
            color: ThemeHelper.mainBrand(context),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  /// فیلد ورود کد تأیید
  Widget _buildCodeField() {
    return SizedBox(
      height: 60,
      width: 345,
      child: MTextField(
        onSubmitted: (p0) => _check(),
        key: _codeKey,
        inputType: TextInputType.number,
        controller: _codeController,
        hint: "کد تایید را وارد کنید",
        textAlign: TextAlign.center,
      ),
    );
  }

  /// بخش ارسال مجدد کد
  Widget _buildResendSection() {
    return Column(
      children: [
        MText(text: "ایمیلی دریافت نکردید؟"),
        const SizedBox(height: 6),
        ResendCodeTimer(
          duration: 120, // زمان منطقی‌تر
          onResend: () async {
            try {
              !widget.isResetPassword
                  ? await Auth.sendCode(widget.email, context)
                  : await ResetPasswordService.sendCode(widget.email, context);
            } catch (e) {
              _showError('ارسال مجدد کد ناموفق بود. لطفاً دوباره امتحان کنید.');
            }
          },
        ),
      ],
    );
  }

  /// نمایش لوگو
  Widget _buildLogo() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Opacity(
        opacity: 0.3,
        child: Image.asset("assets/images/logo.png", width: 45),
      ),
    );
  }

  /// دکمه تأیید و ادامه
  Widget _buildSubmitButton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 50,
          width: 345,
          child: MBtnLoading(text: 'تایید', onPressed: _check),
        ),
      ],
    );
  }
}
