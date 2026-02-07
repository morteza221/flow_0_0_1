import 'package:flow/config.dart';
import 'package:flow/model/message.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/date_convertor.dart';
import 'package:flow/utils/width_a_height_context.dart';
import 'package:flow/widget/common/profile.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final bool showDate;
  final int boardId;
  final Function()? onTapDelete;
  final Function()? onTapEdit;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.showDate = false,
    this.onTapDelete,
    this.onTapEdit,
    required this.boardId,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = widthContext(context);
    final isVerySmallScreen = screenWidth < 490;
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: isMe
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        if (showDate) _buildDateSeparator(context),

        Padding(
          padding: EdgeInsets.only(
            left: isMe ? (isVerySmallScreen ? 14 : 50) : 8,
            right: isMe ? 8 : (isVerySmallScreen ? 14 : 50),
            top: 4,
            bottom: 4,
          ),
          child: Row(
            mainAxisAlignment: isMe
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // آواتار برای پیام‌های دیگران (سمت چپ)
              if (!isMe) ...[
                if (!isVerySmallScreen) Profile(name: message.senderName),
                if (!isVerySmallScreen) SizedBox(width: 4),
              ],

              // حباب پیام
              Expanded(
                child: Column(
                  crossAxisAlignment: isMe
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Container(
                      constraints: BoxConstraints(
                        maxWidth: isVerySmallScreen 
                            ? screenWidth - (isMe ? 22 : 22)
                            : 400,
                      ),
                      decoration: BoxDecoration(
                        color: isMe
                            ? ThemeHelper.mainBrand(context).withAlpha(60)
                            : ThemeHelper.secondBackground(context),
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(12),
                          topRight: const Radius.circular(12),
                          bottomLeft: Radius.circular(isMe ? 12 : 2),
                          bottomRight: Radius.circular(isMe ? 2 : 12),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 2,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: _buildMessageContent(context, isVerySmallScreen),
                    ),
                    _buildTimeAndEditStatus(isVerySmallScreen),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateSeparator(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: ThemeHelper.secondBackground(context),
            borderRadius: BorderRadius.circular(12),
          ),
          child: MText(
            text: _formatDate(message.createdAt.toLocal()),
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageContent(BuildContext context, bool isVerySmallScreen) {
    switch (message.type) {
      case "system":
        return _buildMessageSystem(context);
      default:
        return _buildTextMessage(isVerySmallScreen);
    }
  }

  Widget _buildTextMessage(bool isVerySmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isVerySmallScreen ? 10 : 12,
        vertical: isVerySmallScreen ? 6 : 8,
      ),
      child: Column(
        crossAxisAlignment: isMe
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          // نمایش نام فرستنده فقط برای پیام دیگران
          if (!isMe) ...[
            MText(
              text: message.senderName,
              fontSize: isVerySmallScreen ? 11 : 12,
              fontWeight: FontWeight.bold,
              textAlign: isMe ? TextAlign.right : TextAlign.left,
              overflow: TextOverflow.ellipsis,
              color: Colors.greenAccent,
            ),
            SizedBox(height: isVerySmallScreen ? 3 : 4),
          ],

          MText(
            text: message.content,
            fontSize: isVerySmallScreen ? 13 : 14,
            textAlign: isMe ? TextAlign.right : TextAlign.left,
            overflow: TextOverflow.clip,
          ),
        ],
      ),
    );
  }

  Widget _buildTimeAndEditStatus(bool isVerySmallScreen) {
    return Padding(
      padding: EdgeInsets.only(
        top: isVerySmallScreen ? 2 : 4,
        right: isMe ? 0 : 0,
        left: isMe ? 0 : 0,
      ),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isMe) ...[
            GestureDetector(
              onTap: onTapDelete,
              child: MText(
                text: "حذف", 
                fontSize: isVerySmallScreen ? 11 : 12,
                opacity: 0.6
              ),
            ),
            SizedBox(width: isVerySmallScreen ? 4 : 6),
            GestureDetector(
              onTap: onTapEdit,
              child: MText(
                text: "ویرایش", 
                fontSize: isVerySmallScreen ? 11 : 12,
                opacity: 0.6
              ),
            ),
            SizedBox(width: isVerySmallScreen ? 4 : 6),
          ],
          if (message.isEdited) ...[
            MText(
              text: '(ویرایش شده)',
              fontSize: isVerySmallScreen ? 9 : 10,
              color: isMe ? Colors.white.withOpacity(0.7) : Colors.grey[600],
            ),
            SizedBox(width: isVerySmallScreen ? 2 : 4),
          ],
          MText(
            text: _formatTime(message.createdAt.toLocal()),
            opacity: isMe ? 0.7 : 1,
            fontSize: isVerySmallScreen ? 10 : 11,
          ),
          if (!isMe) SizedBox(width: isVerySmallScreen ? 4 : 6),
        ],
      ),
    );
  }

  Widget _buildMessageSystem(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: ThemeHelper.secondBackground(context),
            borderRadius: BorderRadius.circular(12),
          ),
          child: MText(
            text: _formatDate(message.createdAt), 
            fontSize: 12
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (now.day == date.day) return 'امروز';
    if (now.day - date.day == 1) return 'دیروز';

    return '${date.day} ${DateConverter.getMonthName(date.month)}';
  }

  String _formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}