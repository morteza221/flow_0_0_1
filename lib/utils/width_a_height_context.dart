import 'package:flutter/widgets.dart';

double widthContext(context) {
  return MediaQuery.of(context).size.width;
}

double heightContext(context) {
  return MediaQuery.of(context).size.height;
}
