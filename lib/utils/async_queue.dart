// utils/async_queue.dart
class AsyncQueue {
  static final List<QueueItem> _queue = [];
  static bool _isProcessing = false;

  static Future<void> addToQueue({
    required Future Function() task,
    String? id,
    Function()? onSuccess,
    Function(dynamic error)? onError,
    bool persist = true, // حتی با بسته شدن صفحه هم ادامه بده
  }) async {
    final item = QueueItem(
      task: task,
      id: id,
      onSuccess: onSuccess,
      onError: onError,
      persist: persist,
    );
    
    _queue.add(item);
    _processQueue();
  }

  static void _processQueue() async {
    if (_isProcessing || _queue.isEmpty) return;
    
    _isProcessing = true;
    
    while (_queue.isNotEmpty) {
      final item = _queue.first;
      
      try {
        await item.task();
        item.onSuccess?.call();
      } catch (error) {
        item.onError?.call(error);
      } finally {
        _queue.removeAt(0);
      }
    }
    
    _isProcessing = false;
  }

  // حذف عملیات از صف
  static void removeFromQueue(String id) {
    _queue.removeWhere((item) => item.id == id);
  }

  // بررسی وجود عملیات در صف
  static bool hasPendingOperations() {
    return _queue.isNotEmpty;
  }
}

class QueueItem {
  final Future Function() task;
  final String? id;
  final Function()? onSuccess;
  final Function(dynamic error)? onError;
  final bool persist;

  QueueItem({
    required this.task,
    this.id,
    this.onSuccess,
    this.onError,
    this.persist = true,
  });
}