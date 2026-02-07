import 'package:flutter/material.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:flow/utils/date_convertor.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/widget/common/text.dart';

class PersianCalendarFlow extends StatefulWidget {
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;
  final bool showFooter;
  final Function(DateTime? start, DateTime? end)? onRangeSelected;

  const PersianCalendarFlow({
    super.key,
    this.initialStartDate,
    this.initialEndDate,
    this.showFooter = false,
    this.onRangeSelected,
  });

  @override
  State<PersianCalendarFlow> createState() => _PersianCalendarFlowState();
}

class _PersianCalendarFlowState extends State<PersianCalendarFlow> {
  DateTime? _start;
  DateTime? _end;

  bool _enableStart = false;
  bool _enableEnd = false;

  late Jalali _currentMonth;

  static const double _dayCellHeight = 36;
  static const double _daySpacing = 2;

  @override
  void initState() {
    super.initState();

    _start = widget.initialStartDate;
    _end = widget.initialEndDate;

    _enableStart = _start != null;
    _enableEnd = _end != null;

    _currentMonth = Jalali.fromDateTime(_start ?? _end ?? DateTime.now());
  }

  // ==================== UI ====================

  @override
  Widget build(BuildContext context) {
    final days = _getDaysInMonth(_currentMonth);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          _buildWeekDays(),
          const SizedBox(height: 4),
          _buildDaysGrid(days),
          if (widget.showFooter) _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                icon: Icon(
                  Icons.keyboard_double_arrow_right,
                  color: ThemeHelper.icon(context).withAlpha(140),
                  size: 16,
                ),
                onPressed: () =>
                    setState(() => _currentMonth = _currentMonth.addYears(-1)),
              ),
              IconButton(
                icon: Icon(
                  Icons.chevron_left,
                  color: ThemeHelper.icon(context).withAlpha(140),
                  size: 16,
                ),
                onPressed: () =>
                    setState(() => _currentMonth = _currentMonth.addMonths(-1)),
              ),
            ],
          ),
          Column(
            children: [
              MText(
                text: DateConverter.getMonthName(_currentMonth.month),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              Opacity(
                opacity: 0.5,
                child: MText(text: _currentMonth.year.toString(), fontSize: 12),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(
                  Icons.chevron_right,
                  color: ThemeHelper.icon(context).withAlpha(140),
                  size: 16,
                ),
                onPressed: () =>
                    setState(() => _currentMonth = _currentMonth.addMonths(1)),
              ),
              IconButton(
                icon: Icon(
                  Icons.keyboard_double_arrow_left,
                  color: ThemeHelper.icon(context).withAlpha(140),
                  size: 16,
                ),
                onPressed: () =>
                    setState(() => _currentMonth = _currentMonth.addYears(1)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeekDays() {
    const days = ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'];
    return Row(
      children: days
          .map(
            (d) => Expanded(
              child: Center(child: MText(text: d)),
            ),
          )
          .toList(),
    );
  }

  Widget _buildDaysGrid(List<Jalali?> days) {
    final rows = (days.length / 7).ceil();
    final gridHeight = rows * _dayCellHeight + (rows - 1) * _daySpacing;

    return SizedBox(
      height: gridHeight,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: days.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7,
          mainAxisSpacing: _daySpacing,
          crossAxisSpacing: 4,
          mainAxisExtent: _dayCellHeight,
        ),
        itemBuilder: (_, i) {
          final day = days[i];
          if (day == null) return const SizedBox();

          final date = day.toDateTime();
          final isToday = _isSameDay(date, DateTime.now());
          final isStart = _start != null && _isSameDay(date, _start!);
          final isEnd = _end != null && _isSameDay(date, _end!);
          final isInRange =
              _start != null &&
              _end != null &&
              date.isAfter(_start!) &&
              date.isBefore(_end!);

          return GestureDetector(
            onTap: () => _onDateTap(date),
            child: Container(
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: isStart || isEnd
                    ? ThemeHelper.mainBrand(context)
                    : isInRange
                    ? ThemeHelper.mainBrand(context).withAlpha(24)
                    : null,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: MText(
                  text: day.day.toString(),
                  color: isToday && !isStart && !isEnd
                      ? Colors.blue
                      : isStart || isEnd
                      ? Colors.white
                      : null,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildDateRow("شروع", _start, _enableStart, () {
                setState(() {
                  _enableStart = !_enableStart;
                  if (!_enableStart) _start = null;
                  _emit();
                });
              }),
              const SizedBox(height: 8),
              _buildDateRow("سررسید", _end, _enableEnd, () {
                setState(() {
                  _enableEnd = !_enableEnd;
                  if (!_enableEnd) _end = null;
                  _emit();
                });
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateRow(
    String label,
    DateTime? date,
    bool enabled,
    VoidCallback toggle,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        InkWell(
          onTap: toggle,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: enabled ? Colors.blue : null,
              border: Border.all(color: ThemeHelper.border(context)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: enabled
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : null,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: ThemeHelper.border(context)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Opacity(
            opacity: date != null ? 1 : .3,
            child: MText(
              text: date != null
                  ? DateConverter.convertToJalaali(date)
                  : "روز/ماه/سال",
            ),
          ),
        ),
      ],
    );
  }

  // ==================== LOGIC ====================

  void _onDateTap(DateTime date) {
    setState(() {
      if (!_enableStart && !_enableEnd) {
        _enableEnd = true;
        _end = date;
        _emit();
        return;
      }

      if (_enableStart && !_enableEnd) {
        _start = date;
      } else if (!_enableStart && _enableEnd) {
        _end = date;
      } else {
        if (_start == null || date.isBefore(_start!)) {
          _start = date;
        } else {
          _end = date;
        }
      }
      _emit();
    });
  }

  void _emit() {
    widget.onRangeSelected?.call(_start, _end);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<Jalali?> _getDaysInMonth(Jalali month) {
    final days = <Jalali?>[];
    final first = Jalali(month.year, month.month, 1);
    final offset = (first.weekDay + 6) % 7;

    for (int i = 0; i < offset; i++) days.add(null);
    for (int d = 1; d <= first.monthLength; d++) {
      days.add(Jalali(month.year, month.month, d));
    }

    while (days.length % 7 != 0) days.add(null);
    return days;
  }
}
