import 'dart:async';
import 'package:flow/config.dart';
import 'package:flow/model/message.dart';
import 'package:flow/model/message_changes.dart';
import 'package:flow/service/polling.dart';
import 'package:flow/utils/message_respority.dart';
import 'package:get/get.dart';

class MessageController extends GetxController {
  final MessageRepository repo = MessageRepository();
  Timer? _messagePollTimer;

  // =============== INITIALIZATION ===============

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    await loadInitialMessages();
    _startPolling();
  }

  @override
  void onClose() {
    _messagePollTimer?.cancel();
    _messagePollTimer = null;
    print('🛑 Message polling stopped');
    super.onClose();
  }

  // =============== DATA LOADING ===============

  Future<void> loadInitialMessages() async {
    try {
      final changes = await PollingService.fetchChangesMessages(0);
      repo.messageSyncToken.value = changes.syncToken;

      // پردازش پیام‌های اولیه
      for (var message in changes.messages) {
        addOrUpdateMessage(message);
      }

      _processDeletedMessages(changes.deletedMessages);

      print(
        '✅ Initial messages loaded via fetch. Sync token: ${repo.messageSyncToken.value}',
      );
      print(
        '📊 Stats - Total messages: ${repo.messagesMap.length}, '
        'Cards with messages: ${repo.messagesByCard.length}',
      );
    } catch (e) {
      print('❌ Error loading initial messages: $e');
    }
  }

  // =============== MESSAGE METHODS ===============

  List<MessageModel> getMessagesByCard(int cardId) {
    return repo.getMessagesByCard(cardId);
  }

  MessageModel? getMessageById(int messageId) {
    return repo.getMessageById(messageId);
  }

  List<MessageModel> getRecentMessagesByUser(int userId, {int limit = 20}) {
    final List<MessageModel> result = [];

    for (final message in repo.messagesMap.values) {
      if (message.senderId == userId) {
        result.add(message);
        if (result.length >= limit) break;
      }
    }

    return result;
  }

  // =============== MESSAGE OPTIMISTIC UPDATE ===============

  void optimisticUpdateMessage(MessageModel updatedMessage) {
    final messageId = updatedMessage.id;
    final oldMessage = repo.messagesMap[messageId];

    if (oldMessage == null) return;

    // به‌روزرسانی در messagesMap
    repo.messagesMap[messageId] = updatedMessage;

    // اگر cardId تغییر کرده باشد
    final oldCardId = oldMessage.cardId;
    final newCardId = updatedMessage.cardId;

    if (oldCardId != newCardId) {
      // حذف از card قدیم
      if (repo.messagesByCard.containsKey(oldCardId)) {
        repo.messagesByCard[oldCardId]?.removeWhere((m) => m.id == messageId);
      }

      // اضافه به card جدید
      repo.messagesByCard[newCardId] ??= [];
      repo.messagesByCard[newCardId]!.removeWhere((m) => m.id == messageId);
      repo.messagesByCard[newCardId]!.add(updatedMessage);

      // مرتب‌سازی
      repo.messagesByCard[newCardId]!.sort(
        (a, b) => b.createdAt.compareTo(a.createdAt),
      );
    } else {
      // اگر card تغییر نکرده، فقط پیام رو در card فعلی به‌روز کن
      if (repo.messagesByCard.containsKey(oldCardId)) {
        final index = repo.messagesByCard[oldCardId]!.indexWhere(
          (m) => m.id == messageId,
        );
        if (index != -1) {
          repo.messagesByCard[oldCardId]![index] = updatedMessage;
        }
      }
    }

    // برای رفرش کردن GetBuilderها
    update();
    print('🔄 Message updated optimistically: ${messageId}');
  }

  // اضافه کردن این متد جدید:
  void replaceTempMessage(int tempId, MessageModel serverMessage) {
    // 1. حذف پیام موقت
    if (repo.messagesMap.containsKey(tempId)) {
      // حذف از messagesMap
      repo.messagesMap.remove(tempId);

      // حذف از messagesByCard
      final cardId = serverMessage.cardId;
      if (repo.messagesByCard.containsKey(cardId)) {
        repo.messagesByCard[cardId]?.removeWhere((m) => m.id == tempId);
      }
    }

    // 2. اضافه کردن پیام سرور
    addOrUpdateMessage(serverMessage);

    update();
    print('🔄 Temp message replaced: $tempId → ${serverMessage.id}');
  }

  // یا متد updateMessageId اگر قبلاً وجود دارد:
  void updateMessageId(int oldId, int newId) {
    final message = repo.messagesMap[oldId];
    if (message != null) {
      // حذف قدیمی
      _removeMessage(oldId);

      // اضافه کردن جدید با ID درست
      final updatedMessage = message.copyWith(id: newId);
      addOrUpdateMessage(updatedMessage);

      update();
      print('🔄 Message ID updated: $oldId → $newId');
    }
  }

  // ارسال پیام جدید (اپتیمایز)
  MessageModel sendMessageOptimistic({
    required String content,
    required int senderId,
    required int cardId,
    required String senderName,
    String? senderImage,
    String type = 'text',
  }) {
    final tempId =
        -DateTime.now().millisecondsSinceEpoch; // ID منفی برای پیام‌های موقت

    final newMessage = MessageModel(
      id: tempId,
      type: type,
      content: content,
      senderId: senderId,
      cardId: cardId,
      activityId: null,
      isEdited: false,
      senderName: senderName,
      senderImage: senderImage,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    addOrUpdateMessage(newMessage);
    update();

    print('🔄 Message sent optimistically: $tempId');
    return newMessage;
  }
  // =============== NEW MESSAGES METHODS ===============

  // علامت‌گذاری کارت به عنوان بازدید شده
  void markCardAsRead(int cardId) {
    repo.markCardAsVisited(cardId);
    update(); // برای به‌روزرسانی UI
    print('✅ Card marked as read: $cardId');
  }

  // گرفتن تعداد پیام‌های جدید یک کارت
  int getNewMessagesCount(int cardId) {
    return repo.getNewMessagesCount(cardId);
  }

  // گرفتن پیام‌های جدید یک کارت
  List<MessageModel> getNewMessages(int cardId) {
    return repo.getNewMessages(cardId);
  }

  // گرفتن تعداد کل پیام‌های جدید
  int getTotalNewMessagesCount() {
    return repo.getTotalNewMessagesCount();
  }

  // گرفتن لیست کارت‌هایی که پیام جدید دارند
  Map<int, int> getCardsWithNewMessages() {
    return repo.getCardsWithNewMessages();
  }

  // ریست کردن شمارش پیام‌های جدید یک کارت
  void resetNewMessagesCount(int cardId) {
    repo.resetNewMessagesCount(cardId);
    update();
  }

  // ریست کردن همه شمارش‌ها
  void resetAllNewMessagesCounts() {
    repo.resetAllNewMessagesCounts();
    update();
  }

  // گرفتن پیام‌های جدید خوانده نشده (برای نمایش در نوتیفیکیشن)
  List<MessageModel> getUnreadMessages() {
    final List<MessageModel> allUnread = [];

    for (final cardId in repo.messagesByCard.keys) {
      final newMessages = getNewMessages(cardId);
      allUnread.addAll(newMessages);
    }

    return allUnread;
  }

  // بررسی وجود پیام جدید در یک کارت
  bool hasNewMessages(int cardId) {
    return getNewMessagesCount(cardId) > 0;
  }

  // گرفتن آخرین پیام جدید
  MessageModel? getLatestNewMessage() {
    final unreadMessages = getUnreadMessages();
    if (unreadMessages.isEmpty) return null;

    // مرتب‌سازی بر اساس زمان (جدیدترین اول)
    unreadMessages.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return unreadMessages.first;
  }

  int? _findTempMessageId(MessageModel serverMessage) {
    return repo.messagesMap.values
        .where(
          (m) =>
              m.id < 0 &&
              m.cardId == serverMessage.cardId &&
              m.senderId == serverMessage.senderId &&
              m.content == serverMessage.content,
        )
        .map((m) => m.id)
        .cast<int?>()
        .firstWhere((id) => id != null, orElse: () => null);
  }

  // =============== POLLING ===============

  void _startPolling() {
    _messagePollTimer?.cancel();
    _messagePollTimer = Timer.periodic(Duration(seconds: messagePolling), (_) async {
      await _fetchMessageChanges();
    });
    print('🔄 Message polling started every 7 seconds');
  }

  Future<void> _fetchMessageChanges() async {
    try {
      final changes = await PollingService.fetchChangesMessages(
        repo.messageSyncToken.value,
      );

      if (changes.hasChanges) {
        _processMessageChanges(changes);
        repo.messageSyncToken.value = changes.syncToken;

        print(
          '🔄 Message changes applied. New sync token: ${changes.syncToken}',
        );
        print(
          '📈 Updates - New messages: ${changes.messages.length}, '
          'Deleted messages: ${changes.deletedMessages.length}',
        );
      }
    } catch (e) {
      print('❌ Error fetching message changes: $e');
    }
  }

  void _processMessageChanges(MessageChangesModel changes) {
    for (var message in changes.messages) {
      addOrUpdateMessage(message);
    }

    _processDeletedMessages(changes.deletedMessages);
    update();
  }

  void _processDeletedMessages(List<int> deletedMessageIds) {
    if (deletedMessageIds.isEmpty) return;

    print('🗑️ Processing deleted messages: $deletedMessageIds');

    for (var messageId in deletedMessageIds) {
      _removeMessage(messageId);
    }
  }

  // =============== PRIVATE HELPER METHODS ===============

  void addOrUpdateMessage(MessageModel message) {
    final cardId = message.cardId;

    // 🔹 اگر پیام سرور است (ID مثبت)
    if (message.id > 0) {
      // 1️⃣ حذف تمام optimistic های قدیمی که قبل از زمان پیام سرور هستند
      final tempMessages = repo.messagesMap.values
          .where(
            (m) =>
                m.id < 0 &&
                m.cardId == message.cardId &&
                m.senderId == message.senderId &&
                m.createdAt.isBefore(message.createdAt),
          )
          .toList();

      for (var temp in tempMessages) {
        _removeMessage(temp.id);
      }

      // 2️⃣ اگر پیام سرور قبلاً اضافه شده، دوباره add نکن
      if (repo.messagesMap.containsKey(message.id)) {
        return;
      }
    }

    // 🔹 اضافه کردن پیام به messagesMap
    repo.messagesMap[message.id] = message;

    // 🔹 اضافه یا به‌روز کردن در messagesByCard
    repo.messagesByCard[cardId] ??= [];
    final index = repo.messagesByCard[cardId]!.indexWhere(
      (m) => m.id == message.id,
    );

    if (index != -1) {
      repo.messagesByCard[cardId]![index] = message;
    } else {
      repo.messagesByCard[cardId]!.add(message);
    }

    // 🔹 مرتب‌سازی بر اساس createdAt (جدیدترین اول)
    repo.messagesByCard[cardId]!.sort(
      (a, b) => b.createdAt.compareTo(a.createdAt),
    );

    // 🔹 به‌روزرسانی GetX
    update();
  }

  void _removeMessage(int messageId) {
    MessageModel? message = repo.messagesMap[messageId];
    if (message != null) {
      final cardId = message.cardId;
      final oldList = repo.messagesByCard[cardId];
      if (oldList != null) {
        repo.messagesByCard[cardId] = oldList
            .where((m) => m.id != messageId)
            .toList();
      }
    }
    repo.messagesMap.remove(messageId);
  }

  // =============== SYNC STATUS ===============

  int get currentMessageSyncToken => repo.messageSyncToken.value;

  // =============== SEARCH & FILTER METHODS ===============

  List<MessageModel> searchMessages(String query) {
    return repo.messagesMap.values
        .where(
          (message) =>
              message.content.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
  }

  List<MessageModel> getMessagesBySender(int senderId) {
    return repo.messagesMap.values
        .where((message) => message.senderId == senderId)
        .toList();
  }

  List<MessageModel> getMessagesByType(String type) {
    return repo.messagesMap.values
        .where((message) => message.type == type)
        .toList();
  }

  // =============== CLEANUP METHODS ===============

  void clearCardMessages(int cardId) {
    final messages = repo.messagesByCard[cardId] ?? [];
    for (var message in messages) {
      repo.messagesMap.remove(message.id);
    }
    repo.messagesByCard.remove(cardId);
    update();
    print('🗑️ All messages cleared for card: $cardId');
  }

  void clearAllMessages() {
    repo.messagesMap.clear();
    repo.messagesByCard.clear();
    repo.messageSyncToken.value = 0;
    update();
    print('🗑️ All messages cleared');
  }

  void deleteMessage(int messageId) {}
}
