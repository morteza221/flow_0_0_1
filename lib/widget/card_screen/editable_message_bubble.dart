import 'package:flow/config.dart';
import 'package:flow/model/message.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/date_convertor.dart';
import 'package:flow/utils/width_a_height_context.dart';
import 'package:flow/widget/common/profile.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/common/text_field.dart';
import 'package:flutter/material.dart';

class EditableMessageBubble extends StatefulWidget {
  final MessageModel message;
  final bool isMe;
  final bool showDate;
  final Function(String) onSave;
  final Function() onCancel;
  final String initialText;

  const EditableMessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.showDate,
    required this.onSave,
    required this.onCancel,
    required this.initialText,
  });

  @override
  State<EditableMessageBubble> createState() => _EditableMessageBubbleState();
}

class _EditableMessageBubbleState extends State<EditableMessageBubble> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = widthContext(context);
    final isVerySmallScreen = screenWidth < 490;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: widget.isMe
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        if (widget.showDate) _buildDateSeparator(context),

        Padding(
          padding: EdgeInsets.only(
            left: widget.isMe ? (isVerySmallScreen ? 14 : 50) : 8,
            right: widget.isMe ? 8 : (isVerySmallScreen ? 14 : 50),
            top: 4,
            bottom: 4,
          ),
          child: Row(
            mainAxisAlignment: widget.isMe
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // آواتار برای پیام‌های دیگران (سمت چپ)
              if (!widget.isMe) ...[
                if (!isVerySmallScreen)
                  Profile(name: widget.message.senderName),
                if (!isVerySmallScreen) SizedBox(width: 4),
              ],

              // حباب پیام (تبدیل شده به تکست فیلد)
              Expanded(
                child: Column(
                  crossAxisAlignment: widget.isMe
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Container(
                      constraints: BoxConstraints(
                        maxWidth: isVerySmallScreen
                            ? screenWidth - (widget.isMe ? 22 : 22)
                            : 400,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(12),
                          topRight: const Radius.circular(12),
                          bottomLeft: Radius.circular(widget.isMe ? 12 : 2),
                          bottomRight: Radius.circular(widget.isMe ? 2 : 12),
                        ), 
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: isVerySmallScreen ? 6 : 8,
                        ),
                        child: Column(
                          crossAxisAlignment: widget.isMe
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            // نمایش نام فرستنده فقط برای پیام دیگران
                            if (!widget.isMe) ...[
                              MText(
                                text: widget.message.senderName,
                                fontSize: isVerySmallScreen ? 11 : 12,
                                fontWeight: FontWeight.bold,
                                textAlign: widget.isMe
                                    ? TextAlign.right
                                    : TextAlign.left,
                                overflow: TextOverflow.ellipsis,
                                color: Colors.greenAccent,
                              ),
                              SizedBox(height: isVerySmallScreen ? 3 : 4),
                            ],

                            // تکست فیلد برای ویرایش (بدون border و background)
                            SizedBox(
                              width: double.infinity,
                              child: MTextField(
                                fontSize: 13,
                                controller: _controller,
                                textAlign: TextAlign.right,
                                maxLines: null,
                                minLines: 2,
                                onSubmitted: (text) {
                                  if (text.trim().isNotEmpty) {
                                    widget.onSave(text);
                                  } else {
                                    widget.onCancel();
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // دکمه‌های ذخیره و لغو
                    Padding(
                      padding: EdgeInsets.only(
                        top: isVerySmallScreen ? 2 : 4,
                        right: widget.isMe ? 0 : 0,
                        left: widget.isMe ? 0 : 0,
                      ),
                      child: Row(
                        mainAxisAlignment: widget.isMe
                            ? MainAxisAlignment.end
                            : MainAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () {
                              final text = _controller.text.trim();
                              if (text.isNotEmpty) {
                                widget.onSave(text);
                              } else {
                                widget.onCancel();
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: MText(
                                text: "ذخیره",
                                fontSize: isVerySmallScreen ?  12 : 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(width: isVerySmallScreen ? 4 : 6),
                          GestureDetector(
                            onTap: widget.onCancel,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: ThemeHelper.secondBackground(context),
                                borderRadius: BorderRadius.circular(mSradius-2),
                              ),
                              child: MText(
                                text: "لغو",
                                fontSize: isVerySmallScreen ? 12 : 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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
            text: _formatDate(widget.message.createdAt.toLocal()),
            fontSize: 12,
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
}
