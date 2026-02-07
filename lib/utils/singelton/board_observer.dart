// boards_observer.dart
// for sink starred boards in homeScreen
import 'dart:ui';

class BoardsObserver {
  static final BoardsObserver _instance = BoardsObserver._();
  factory BoardsObserver() => _instance;
  BoardsObserver._();

  VoidCallback? _onStarChanged;

  void setStarCallback(VoidCallback callback) {
    _onStarChanged = callback;
  }

  void notifyStarChanged() {
    _onStarChanged?.call();
  }

  void clear() {
    _onStarChanged = null;
  }
}
