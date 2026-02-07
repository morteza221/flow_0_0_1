import 'package:flow/model/message.dart';
import 'package:get/get.dart';

class MessageRepository {
  static final MessageRepository _instance = MessageRepository._internal();
  factory MessageRepository() => _instance;
  MessageRepository._internal();

  // پیام‌ها براساس cardId
  final RxMap<int, List<MessageModel>> messagesByCard = <int, List<MessageModel>>{}.obs;
  
  // همه پیام‌ها در یک Map
  final RxMap<int, MessageModel> messagesMap = <int, MessageModel>{}.obs;

  // syncToken برای پیام‌ها
  final RxInt messageSyncToken = 0.obs;

   // برای ذخیره زمان آخرین بازدید هر کارت
  final RxMap<int, DateTime> _lastVisitTimeByCard = <int, DateTime>{}.obs;
  
  // ==================== متدهای کمکی ====================

  List<MessageModel> getMessagesByCard(int cardId) {
    return messagesByCard[cardId] ?? [];
  }

  MessageModel? getMessageById(int messageId) {
    return messagesMap[messageId];
  }

  List<MessageModel> getLastMessagesForCards(List<int> cardIds, {int limit = 1}) {
    final List<MessageModel> result = [];
    
    for (final cardId in cardIds) {
      final messages = messagesByCard[cardId];
      if (messages != null && messages.isNotEmpty) {
        result.addAll(messages.take(limit));
      }
    }
    
    return result;
  }

  Map<int, MessageModel?> getLastMessageByCard() {
    final Map<int, MessageModel?> result = {};
    
    for (final entry in messagesByCard.entries) {
      final messages = entry.value;
      if (messages.isNotEmpty) {
        result[entry.key] = messages.first; // چون مرتب شده جدیدترین اول
      }
    }
    
    return result;
  }

  // ==================== آمار ====================

  Map<String, dynamic> getStats() {
    int totalMessages = messagesMap.length;
    int totalCardsWithMessages = messagesByCard.length;
    int totalTextMessages = messagesMap.values.where((m) => m.type == 'text').length;
    int totalEditedMessages = messagesMap.values.where((m) => m.isEdited).length;
    
    return {
      'total_messages': totalMessages,
      'total_cards_with_messages': totalCardsWithMessages,
      'text_messages': totalTextMessages,
      'edited_messages': totalEditedMessages,
      'sync_token': messageSyncToken.value,
    };
  }

  // ==================== جستجو ====================

  List<MessageModel> searchInCard(int cardId, String query) {
    final messages = messagesByCard[cardId] ?? [];
    return messages
        .where((message) => message.content.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  List<MessageModel> searchInAllCards(String query) {
    return messagesMap.values
        .where((message) => message.content.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  // ==================== فیلتر ====================

  List<MessageModel> getMessagesBySender(int senderId) {
    return messagesMap.values
        .where((message) => message.senderId == senderId)
        .toList();
  }

  List<MessageModel> getMessagesByType(String type) {
    return messagesMap.values
        .where((message) => message.type == type)
        .toList();
  }

  // ==================== گروه‌بندی ====================

  Map<int, List<MessageModel>> groupMessagesBySender() {
    final Map<int, List<MessageModel>> result = {};
    
    for (final message in messagesMap.values) {
      result[message.senderId] ??= [];
      result[message.senderId]!.add(message);
    }
    
    return result;
  }

  Map<int, List<MessageModel>> groupMessagesByDay() {
    final Map<int, List<MessageModel>> result = {};
    
    for (final message in messagesMap.values) {
      final day = message.createdAt.day;
      result[day] ??= [];
      result[day]!.add(message);
    }
    
    return result;
  }

  // =============== متدهای پیام‌های جدید ===============

  // تنظیم زمان آخرین بازدید یک کارت
  void markCardAsVisited(int cardId) {
    _lastVisitTimeByCard[cardId] = DateTime.now();
  }

  // گرفتن تعداد پیام‌های جدید یک کارت (از آخرین بازدید)
  int getNewMessagesCount(int cardId) {
    final lastVisit = _lastVisitTimeByCard[cardId];
    if (lastVisit == null) {
      // اگر قبلاً بازدید نکرده، همه پیام‌ها جدید هستند
      return getMessagesByCard(cardId).length;
    }
    
    final messages = getMessagesByCard(cardId);
    return messages
        .where((message) => message.createdAt.isAfter(lastVisit))
        .length;
  }

  // گرفتن تمام پیام‌های جدید یک کارت
  List<MessageModel> getNewMessages(int cardId) {
    final lastVisit = _lastVisitTimeByCard[cardId];
    if (lastVisit == null) {
      return getMessagesByCard(cardId);
    }
    
    return getMessagesByCard(cardId)
        .where((message) => message.createdAt.isAfter(lastVisit))
        .toList();
  }

  // گرفتن تعداد کل پیام‌های جدید در همه کارت‌ها
  int getTotalNewMessagesCount() {
    int total = 0;
    for (final cardId in messagesByCard.keys) {
      total += getNewMessagesCount(cardId);
    }
    return total;
  }

  // گرفتن لیست کارت‌هایی که پیام جدید دارند
  Map<int, int> getCardsWithNewMessages() {
    final Map<int, int> result = {};
    
    for (final cardId in messagesByCard.keys) {
      final newCount = getNewMessagesCount(cardId);
      if (newCount > 0) {
        result[cardId] = newCount;
      }
    }
    
    return result;
  }

  // ریست کردن شمارش پیام‌های جدید یک کارت
  void resetNewMessagesCount(int cardId) {
    _lastVisitTimeByCard[cardId] = DateTime.now();
  }

  // ریست کردن همه شمارش‌ها
  void resetAllNewMessagesCounts() {
    _lastVisitTimeByCard.clear();
  }
}