// lib/utils/singelton/board_observer.dart
import 'dart:ui';

class BoardsObserver {
  static final BoardsObserver _instance = BoardsObserver._internal();
  factory BoardsObserver() => _instance;
  BoardsObserver._internal();

  VoidCallback? _starCallback;

  void setStarCallback(VoidCallback? callback) {
    _starCallback = callback;
  }

  void clearStarCallback() {
    _starCallback = null;
  }

  void notifyStarChanged() {
    _starCallback?.call();
  }
}