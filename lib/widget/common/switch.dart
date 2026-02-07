import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class MSwitch extends StatefulWidget {
 final bool defualtValue;
  final Function(bool) onChanged;
  final String text;
  const MSwitch({super.key, required this.defualtValue, required this.onChanged, required this.text});

  @override
  State<MSwitch> createState() => _MSwitchState();
}

class _MSwitchState extends State<MSwitch> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => widget.onChanged(!widget.defualtValue)),
      child: Row(
        children: [
          Transform.scale(
            scale: 0.65,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Switch(
                value: widget.defualtValue,
                onChanged: (value) {
                widget.onChanged(value);
                },
                activeColor: ThemeHelper.mainBrand(context),
                activeTrackColor: ThemeHelper.mainBrand(context).withAlpha(120),
              ),
            ),
          ),
          MText(text: widget.text),
        ],
      ),
    );
  }
}
