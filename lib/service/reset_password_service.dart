import 'dart:convert';

import 'package:flow/config.dart';
import 'package:flow/screen/auth/code.dart';
import 'package:flow/screen/auth/reset_password.dart';
import 'package:flow/screen/mobile/home.dart';
import 'package:flow/service/auth.dart';
import 'package:flow/utils/dd.dart';
import 'package:flow/widget/common/alert.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ResetPasswordService {
  static Future<void> sendCode(String email, context) async {
    try {
      final r = await http.post(
        Uri.parse("$url/password/send-code"),
        body: {'email': email},
      );
      if (r.statusCode == 404) {
        MAlert.show(context: context, message: "ایمیل وجود ندارد.");
      } else if (r.statusCode == 200) {
        Get.to(() => CodePage(email: email, isResetPassword: true));
      }
      dd(jsonDecode(r.body));
    } catch (e) {
      MAlert.show(
        context: context,
        message: "ارسال کد ناموفق بود. لطفا دوباره امتحان کنید.",
      );
    }
  }

  static Future<void> register(String code, email, context) async {
    try {
      dd("email $email  code $code" );
      final response = await http.post(
        Uri.parse("$url/password/verify-code"),
        body: {'code': code, "email": email},
      );
      dd(response.statusCode);
      if (response.statusCode == 200) {
        Get.to(() => ResetPasswordScreen(email: email));
      } else if (response.statusCode == 401) {
        MAlert.show(
          context: context,
          message: "کد وارد شده اشتباه است. لطفا دوباره امتحان کنید.",
        );
      }
    } catch (e) {
      MAlert.show(
        context: context,
        message: "احراز هویت ناموفق بود reset. لطفا دوباره امتحان کنید.",
      );
    }
  }

  static Future<void> reset(String email, password, passwordC, context) async {
    try {
      final r = await http.post(
        Uri.parse("$url/password/reset"),
        body: {
          "email": email,
          "password": password,
          "password_confirmation": passwordC,
        },
      );
      if (r.statusCode == 200) {
        Auth.saveUser(jsonDecode(r.body));
        Get.offAll(() => HomeScreen());
      }
      dd(r.statusCode);
      if (r.statusCode == 401) {
        MAlert.show(
          context: context,
          message:
              "کد ورودی نامعتبر است.",
        );
      }
     else if (r.statusCode == 422) {
        MAlert.show(
          context: context,
          message:
              "لطفاً رمز عبوری متفاوت از رمز عبور قبلی انتخاب کنید.",
        );
      }
    } catch (e) {
      MAlert.show(
        context: context,
        message: "ثبت نام ناموفق بود. لطفا دوباره امتحان کنید.",
      );
    }
  }
}
