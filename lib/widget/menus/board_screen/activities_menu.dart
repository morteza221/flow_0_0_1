import 'package:flow/model/activities.dart';
import 'package:flow/utils/date_convertor.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/utils/width_a_height_context.dart';
import 'package:flow/widget/menus/common/header_menus.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flow/widget/common/profile.dart';
import 'package:flow/widget/common/scrollbar_side.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ActivitiesMenu extends StatefulWidget {
  final int boardId;
  final Function(int) onMenuChanged;
  const ActivitiesMenu({
    super.key,
    required this.boardId,
    required this.onMenuChanged,
  });

  @override
  State<ActivitiesMenu> createState() => _ActivitiesMenuState();
}

class _ActivitiesMenuState extends State<ActivitiesMenu> {
  final MainController controller = Get.find<MainController>();

  @override
  Widget build(BuildContext context) {
    List<ActivityModel> activities = controller.getActivitiesByBoard(
      widget.boardId,
    );

    return StyleMenu(
      dynamicHeight: true,
      hpadding: 0,
      marginT: 103,
      height: null, // ارتفاع رو null می‌گذاریم تا خودش تنظیم شود
      mainAxisAlignment: MainAxisAlignment.start,
      column: IntrinsicHeight(
        // استفاده از IntrinsicHeight
        child: Column(
          mainAxisSize: MainAxisSize.min, // حیاتی: ارتفاع بر اساس فرزندان
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: HeaderMenus(
                close: () => widget.onMenuChanged(0),
                title: "فعالیت ها",
              ),
            ),
            const SizedBox(height: 4), // فاصله ثابت بین هدر و محتوا

            if (activities.isEmpty)
              SizedBox(
                height: 100, // ارتفاع ثابت برای حالت خالی
                child: Center(child: MText(text: "فعالیتی وجود نداره!")),
              ),

            if (activities.isNotEmpty)
              activities.length > 6
                  ? SizedBox(
                    height: heightContext(context) - 173,
                    child: MScrollBar(
                      verticalThickness: 8,
                      alwaysVisible: true,
                      child: buildActivity(activities: activities),
                    ),
                  )
                  : buildActivity(
                    activities: activities,
                  ), // لیست کوتاه: بدون Expanded
          ],
        ),
      ),
    );
  }

  Widget buildActivity({required List<ActivityModel> activities}) {
    activities.sort((a, b) {
      // اگر هر دو createdAt دارند، بر اساس آن مرتب کن
      if (a.createdAt != null && b.createdAt != null) {
        return b.createdAt!.compareTo(a.createdAt!); // نزولی (جدیدترین اول)
      }
      // اگر یکی null است، آن را به انتها ببر
      if (a.createdAt == null) return 1;
      if (b.createdAt == null) return -1;
      return 0;
    });
    return Padding(
      padding: const EdgeInsets.only(right: 16.0, left: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min, // حیاتی: ارتفاع بر اساس فرزندان
        children:
            activities.map((activity) {
              final name = activity.username;
              final card = controller.getCardById(activity.cardId);
              final cardTitle = card?.title;
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 12), // کاهش margin
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          activity.type=="message"?
                          MText(
                            text: activity.description,
                            textAlign: TextAlign.justify,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 6, // محدود کردن خطوط برای ثبات ارتفاع
                          ):MText(
                            text: "${activity.username} ${activity.description}",
                            textAlign: TextAlign.justify,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 6, // محدود کردن خطوط برای ثبات ارتفاع
                          ),
                          const SizedBox(height: 6),
                          Opacity(opacity: 0.5,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                MText(
                                  text: DateConverter.getJalaaliDayAndMonth(
                                    activity.createdAt!,
                                  ),
                                  color: Colors.blue,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                                const SizedBox(width: 4),
                                if (cardTitle != null)
                                  MText(
                                    text: "در $cardTitle",
                                    fontSize: 12,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Profile(name: name),
                  ],
                ),
              );
            }).toList(),
      ),
    );
  }
}
