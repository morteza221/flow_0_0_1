// import 'dart:async';

// import 'package:flow/model/background_board.dart';

// class BackgroundStream {
//   // بهتر است private باشد
//   static final StreamController<List<BackgroundBoard>> _controller =
//       StreamController<List<BackgroundBoard>>.broadcast();

//   static Stream<List<BackgroundBoard>> get stream => _controller.stream;
  
//   static void addLists(List<BackgroundBoard> list) {
//     // بررسی null بودن لیست و کنترلر
//     if (!_controller.isClosed) {
//       _controller.sink.add(list);
//     }
//   }

//   static void dispose() {
//     if (!_controller.isClosed) {
//       _controller.close();
//     }
//   }
// }