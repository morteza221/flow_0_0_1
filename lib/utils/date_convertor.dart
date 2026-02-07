import 'package:shamsi_date/shamsi_date.dart';

class DateConverter {
  // متد اول: تبدیل رشته به تاریخ میلادی
  static DateTime parseStringToDateTime(String dateString) {
    try {
      if (dateString.contains('/')) {
        // اگر فرمت شمسی هست (با پیشوند 13 یا 14)
        if (dateString.startsWith(RegExp(r'^13|14'))) {
          return _parseJalaaliString(dateString);
        } else {
          // فرمت میلادی با اسلش
          final parts = dateString.split('/');
          if (parts.length == 3) {
            return DateTime(
              int.parse(parts[0]),
              int.parse(parts[1]),
              int.parse(parts[2]),
            );
          }
        }
      } else if (dateString.contains('-')) {
        // فرمت میلادی با دش
        return DateTime.parse(dateString);
      }
      
      throw FormatException('فرمت تاریخ نامعتبر است: $dateString');
    } catch (e) {
      throw FormatException('خطا در تبدیل تاریخ: $dateString');
    }
  }

  // متد دوم: تبدیل تاریخ میلادی به شمسی
  static String convertToJalaali(DateTime dateTime) {
    final jalaali = Jalali.fromDateTime(dateTime);
    return '${jalaali.year}/${_addLeadingZero(jalaali.month)}/${_addLeadingZero(jalaali.day)}';
  }

  // متد سوم: ترکیب دو متد بالا - رشته به شمسی
  static String convertStringToJalaali(String dateString) {
    final dateTime = parseStringToDateTime(dateString);
    return convertToJalaali(dateTime);
  }

  // متد چهارم: گرفتن روز شمسی (عدد)
  static int getJalaaliDay(DateTime dateTime) {
    final jalaali = Jalali.fromDateTime(dateTime);
    return jalaali.day;
  }

  // متد پنجم: گرفتن ماه شمسی (عدد)
  static int getJalaaliMonth(DateTime dateTime) {
    final jalaali = Jalali.fromDateTime(dateTime);
    return jalaali.month;
  }

  // متد ششم: گرفتن نام ماه شمسی
  static String getJalaaliMonthName(DateTime dateTime) {
    final jalaali = Jalali.fromDateTime(dateTime);
    return getMonthName(jalaali.month);
  }

  // متد هفتم: گرفتن سال شمسی
  static int getJalaaliYear(DateTime dateTime) {
    final jalaali = Jalali.fromDateTime(dateTime);
    return jalaali.year;
  }

  // متد هشتم: گرفتن روز و ماه شمسی (مثلا: "۱۷ فروردین")
  static String getJalaaliDayAndMonth(DateTime dateTime) {
    final jalaali = Jalali.fromDateTime(dateTime);
    return '${jalaali.day} ${getMonthName(jalaali.month)}';
  }

  // متد نهم: گرفتن تاریخ کامل شمسی (مثلا: "۱۷ فروردین ۱۴۰۳")
  static String getFullJalaaliDate(DateTime dateTime) {
    final jalaali = Jalali.fromDateTime(dateTime);
    return '${jalaali.day} ${getMonthName(jalaali.month)} ${jalaali.year}';
  }

  // متد کمکی: تبدیل رشته شمسی به میلادی
  static DateTime _parseJalaaliString(String jalaaliString) {
    final parts = jalaaliString.split('/');
    if (parts.length != 3) {
      throw FormatException('فرمت تاریخ شمسی نامعتبر است');
    }
    
    final jalaali = Jalali(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
    
    return jalaali.toDateTime();
  }

  // متد کمکی: نام ماه شمسی
  static String getMonthName(int month) {
    const months = [
      '', 'فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور',
      'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند'
    ];
    
    if (month < 1 || month > 12) {
      throw FormatException('شماره ماه نامعتبر است: $month');
    }
    
    return months[month];
  }

  static String _addLeadingZero(int number) => number.toString().padLeft(2, '0');
}