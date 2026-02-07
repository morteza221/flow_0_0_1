import 'package:flow/config.dart';
import 'package:flow/utils/color_convert.dart';
import 'package:flow/utils/gradient.dart';
import 'package:flutter/widgets.dart';

BoxDecoration imageDecoration({required String type,required String value,double? radius}) {
  return BoxDecoration(
    color: type == "color" ? parseColor(value) : null,
    gradient: type == "gradient" ? parseGradient(value) : null,
    image: type == "image"
        ? DecorationImage(
            image: NetworkImage("$imageUrl/$value"),
            fit: BoxFit.cover,
          )
        : null,
        borderRadius: BorderRadius.circular(radius??0),
        
  );
}
