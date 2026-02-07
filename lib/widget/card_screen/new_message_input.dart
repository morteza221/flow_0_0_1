import 'package:flow/config.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/common/btn.dart';
import 'package:flow/widget/common/text_field.dart';
import 'package:flutter/material.dart';

class NewMessageInput extends StatefulWidget {
  final Function(String) onSend;
  final Function() onCancel;
  final String? initialText;

  const NewMessageInput({
    super.key,
    required this.onSend,
    required this.onCancel,
    this.initialText,
  });

  @override
  State<NewMessageInput> createState() => _NewMessageInputState();
}

class _NewMessageInputState extends State<NewMessageInput> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      widget.onSend(text);
    } else {
      widget.onCancel();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        IntrinsicHeight(
          child: MTextField(
            minLines: 2,
            controller: _controller,
            textAlign: TextAlign.right,
            directionality: TextDirection.rtl,
            autofocus: true,
            hint: 'پیام خود را بنویسید...',
            fontSize: 13,
            onSubmitted: (_) => _handleSend(),
          ),
        ),
        SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SizedBox(
              width: 80,
              child: MBtn(
                text: "ارسال",
                fontSize: 14,
                radius: mSradius,
                onprossed: _handleSend,
              ),
            ),
            SizedBox(width: 8),
            SizedBox(
              width: 80,
              child: MBtn(
                text: "لغو",
                fontSize: 14,
                radius: mSradius,
                backgroundColor: ThemeHelper.secondBackground(context),
                onprossed: widget.onCancel,
              ),
            ),
          ],
        ),
      ],
    );
  }
}