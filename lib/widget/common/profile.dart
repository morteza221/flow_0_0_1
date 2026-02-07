import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class Profile extends StatelessWidget {
  final double? size;
  final double? fontsize;
  final String name;
  const Profile({super.key, this.size = 32, required this.name, this.fontsize});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.green),
      height: size,
      width: size,
      child: Center(
        child: MText(
          text: name.trim().split("")[0],
          color: Colors.white,
          fontSize: fontsize ?? 14,
        ),
      ),
    );
  }
}
