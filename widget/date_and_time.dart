import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class DateTimePicker extends StatefulWidget {
  final ValueChanged<DateTime> onDateTimeSelected;
  final DateTime? initialDateTime;
  final String? initialDateTimeString;
  final String? labelText;
  final DateTime? firstDate;
  final DateTime? lastDate;

  const DateTimePicker({
    super.key,
    required this.onDateTimeSelected,
    this.initialDateTime,
    this.labelText,
    this.firstDate,
    this.lastDate,
    this.initialDateTimeString,
  });

  @override
  State<DateTimePicker> createState() => _DateTimePickerState();
}

class _DateTimePickerState extends State<DateTimePicker> {
  DateTime? _selectedDateTime;

  @override
  void initState() {
    super.initState();
    _initializeDateTime();
  }

  @override
  void didUpdateWidget(DateTimePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialDateTime != widget.initialDateTime ||
        oldWidget.initialDateTimeString != widget.initialDateTimeString) {
      _initializeDateTime();
    }
  }

  /// مقداردهی اولیه تاریخ و زمان
  void _initializeDateTime() {
    if (widget.initialDateTime != null) {
      _selectedDateTime = widget.initialDateTime;
    } else if (widget.initialDateTimeString != null) {
      _selectedDateTime = _parseDateTimeString(widget.initialDateTimeString!);
    } else {
      _selectedDateTime = null;
    }
  }

  /// تجزیه رشته تاریخ به شی DateTime
  DateTime? _parseDateTimeString(String dateString) {
    try {
      String normalizedString = dateString.replaceAll('Z', '').split('+').first;
      return DateTime.parse(normalizedString);
    } catch (e) {
      debugPrint('Error parsing date: $e');
      return null;
    }
  }

  /// نمایش دیالوگ انتخاب تاریخ و زمان
  Future<void> _selectDateTime() async {
    // ذخیره context قبل از async gap
    final context = this.context;

    // انتخاب تاریخ
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime ?? DateTime.now(),
      firstDate: widget.firstDate ?? DateTime(2000),
      lastDate: widget.lastDate ?? DateTime(2100),
      helpText: 'Select date',
      cancelText: 'Cancel',
      confirmText: 'Ok',
    );

    // چک کردن mounted بعد از اولین async gap
    if (!mounted || pickedDate == null) return;

    // انتخاب زمان
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedDateTime != null
          ? TimeOfDay.fromDateTime(_selectedDateTime!)
          : TimeOfDay.now(),
      helpText: 'Choose time',
      cancelText: 'Cancel',
      confirmText: 'Ok',
    );

    // چک کردن mounted بعد از دومین async gap
    if (!mounted || pickedTime == null) return;

    // ترکیب تاریخ و زمان انتخاب شده
    final DateTime finalDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    setState(() {
      _selectedDateTime = finalDateTime;
    });

    // ارسال تاریخ و زمان انتخاب شده به والد
    widget.onDateTimeSelected(finalDateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // نمایش برچسب در صورت وجود
        if (widget.labelText != null) _buildLabel(),

        // نمایش ویجت انتخابگر تاریخ و زمان
        _buildDateTimePicker(),
      ],
    );
  }

  /// ساخت ویجت برچسب
  Widget _buildLabel() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: MText(
        text: widget.labelText!,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  /// ساخت ویجت انتخابگر تاریخ و زمان
  Widget _buildDateTimePicker() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: const Icon(Icons.calendar_today, size: 20),
        title: _buildDateTimeText(),
        trailing: const Icon(Icons.arrow_drop_down),
        onTap: _selectDateTime,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        minLeadingWidth: 0,
      ),
    );
  }

  /// ساخت متن نمایش تاریخ و زمان
 
  Widget _buildDateTimeText() {
    return MText(
      text: _selectedDateTime != null
          ? _formatDateTime(_selectedDateTime!)
          : 'Select date and time',
      color: _selectedDateTime != null ? Colors.black : Colors.grey.shade600,
    );
  }

  /// فرمت دهی تاریخ و زمان برای نمایش
  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.year}/${_twoDigits(dateTime.month)}/${_twoDigits(dateTime.day)} - ${_twoDigits(dateTime.hour)}:${_twoDigits(dateTime.minute)}';
  }

  /// تبدیل اعداد به فرمت دو رقمی
  String _twoDigits(int n) => n.toString().padLeft(2, '0');
}
