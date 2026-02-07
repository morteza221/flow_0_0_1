import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum AlertType { error, success, warning, info }

class MAlert {
  static void show({
    required BuildContext context,
    required String message,
    String? type ,
    Duration duration = const Duration(seconds: 3),
  }) {
    
    Get.snackbar(
      maxWidth: 360,
      "", 
      "",
      backgroundColor: ThemeHelper.secondBackground(context),
      snackPosition: SnackPosition.TOP,
      duration: duration,
      margin: const EdgeInsets.all(24),
      borderRadius: 18,
      shouldIconPulse: false,
      isDismissible: true,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      titleText: SizedBox.shrink(),
      messageText: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 18.0),
              child:_getIcon(type, context) ,
            ),
            Expanded(
              child: MText(
                text: message,
                overflow: TextOverflow.visible,
                maxLines: null,
                textAlign: TextAlign.right,
                fontSize: 14,
                height: 1.8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _getIcon(String? type, BuildContext context) {
    switch (type) {
      case "success":
        return Icon(Icons.check_circle_outline, color: Colors.green);
      case "warning":
                 return Icon(Icons.warning_amber_outlined, color: Colors.orange);


      case "info":
              return Icon(Icons.info_outline, color: Colors.blue);


      default:
               return Icon(Icons.error_outline, color: Colors.red);

    }
  }
}
