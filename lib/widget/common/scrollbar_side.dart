import 'dart:async';
import 'package:flow/theme/dark_color.dart';
import 'package:flow/theme/light_color.dart';
import 'package:flow/theme/theme.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class MScrollBar extends StatefulWidget {
  final Widget child;
  final Axis axis;
  
  // تغییر: اضافه کردن پارامتر controller
  final ScrollController? controller;

  /// ضخامت برای اسکرول عمودی (عرض)
  final double verticalThickness;

  /// ضخامت برای اسکرول افقی (ارتفاع)
  final double horizontalThickness;

  /// رنگ thumb عادی
  final Color thumbColor;

  /// رنگ thumb در هاور
  final Color thumbHoverColor;

  /// رنگ پس‌زمینه ریل (track)
  final Color trackColor;

  /// اندازهٔ دکمه‌های جهت (هر دکمه مربع با سایز این)
  final double arrowButtonSize;

  /// آیا دکمه‌های جهت نمایش داده شوند؟
  final bool showArrowButtons;

  /// همیشه نمایش داده شود (غیرفعال‌سازی auto-hide).
  final bool alwaysVisible;

  /// اگر true، روی موبایل این اسکرول‌بار نمایش داده می‌شود؛
  /// اگر false و پلتفرم موبایل باشد، فقط child نمایش داده می‌شود.
  final bool showOnMobile;

  /// اگر autoHide فعال باشد، این تاخیر بعد از آخرین حرکت قبل از پنهان شدن است.
  final Duration hideDelay;

  /// مدت زمان fade (ثانیه)
  final double fadeDurationSeconds;

  /// حداکثر و حداقل ارتفاع/عرض thumb را می‌توان مشخص کرد
  final double minThumbExtent;
  final double
  maxThumbExtentFactor; // نسبت به viewport; thumb <= viewport * factor

  const MScrollBar({
    super.key,
    required this.child,
    this.controller,
    this.axis = Axis.vertical,
    this.verticalThickness = 10,
    this.horizontalThickness = 10,
    this.thumbColor = const Color(0x33FFFFFF),
    this.thumbHoverColor = const Color(0xAAFFFFFF),
    this.trackColor = const Color(0x08FFFFFF),
    this.arrowButtonSize = 18,
    this.showArrowButtons = false,
    this.alwaysVisible = false,
    this.showOnMobile = false,
    this.hideDelay = const Duration(milliseconds: 900),
    this.fadeDurationSeconds = 0.22,
    this.minThumbExtent = 24,
    this.maxThumbExtentFactor = 0.9,
  });

  @override
  State<MScrollBar> createState() => _MScrollBarState();
}

class _MScrollBarState extends State<MScrollBar>
    with SingleTickerProviderStateMixin {
  late ScrollController _controller; // تغییر: از late استفاده می‌کنیم
  double _thumbExtent = 40;
  double _thumbOffset = 0;
  bool _dragActive = false;
  bool _hovering = false;
  double _opacity = 0; // control for AnimatedOpacity
  Timer? _hideTimer;

  bool get _isMobile {
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  bool get _shouldShowOverlay {
    if (_isMobile && !widget.showOnMobile) return false;
    return true;
  }

  void _ensureVisible() {
    if (!mounted) return;
    if (widget.alwaysVisible) {
      setState(() => _opacity = 1);
      return;
    }
    setState(() => _opacity = 1);
    _hideTimer?.cancel();
    _hideTimer = Timer(widget.hideDelay, () {
      if (!_hovering && mounted && !widget.alwaysVisible) {
        setState(() => _opacity = 0);
      }
    });
  }

  void _updateThumb() {
    if (!mounted || !_controller.hasClients) return;

    final maxScroll = _controller.position.maxScrollExtent;
    final viewport = _controller.position.viewportDimension;

    // compute track size (viewport minus arrow buttons if shown)
    final arrowSpace = widget.showArrowButtons
        ? (widget.arrowButtonSize * 2)
        : 0;
    final trackSize = (viewport - arrowSpace).clamp(0.0, double.infinity);

    if (maxScroll <= 0) {
      // content fits in viewport -> thumb fills track
      setState(() {
        _thumbExtent = trackSize.clamp(
          widget.minThumbExtent,
          viewport * widget.maxThumbExtentFactor,
        );
        _thumbOffset = 0;
      });
      _ensureVisible();
      return;
    }

    final ratio = viewport / (viewport + maxScroll);
    final candidateExtent = (ratio * trackSize).clamp(
      widget.minThumbExtent,
      viewport * widget.maxThumbExtentFactor,
    );

    final movable = (trackSize - candidateExtent).clamp(0.0, double.infinity);

    final newOffset = (_controller.offset / maxScroll) * movable;

    setState(() {
      _thumbExtent = candidateExtent;
      _thumbOffset = newOffset;
    });

    _ensureVisible();
  }

  void _scrollBy(double amount) {
    if (!_controller.hasClients) return;
    final target = (_controller.offset + amount).clamp(
      0.0,
      _controller.position.maxScrollExtent,
    );
    _controller.animateTo(
      target,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
    );
  }

  // jumpTo based on thumb position (drag)
  void _jumpToFromThumb(double thumbPos, double availableTrackSize) {
    if (!_controller.hasClients) return;
    final maxScroll = _controller.position.maxScrollExtent;
    final movable = (availableTrackSize - _thumbExtent).clamp(
      0.0,
      double.infinity,
    );
    if (movable <= 0) {
      _controller.jumpTo(0);
      return;
    }
    final ratio = (thumbPos / movable).clamp(0.0, 1.0);
    _controller.jumpTo(ratio * maxScroll);
  }

  @override
  void initState() {
    super.initState();
    // تغییر: استفاده از کنترلر خارجی یا ایجاد یک کنترلر جدید
    _controller = widget.controller ?? ScrollController();
    _controller.addListener(_updateThumb);
    // if alwaysVisible, show initially
    if (widget.alwaysVisible) _opacity = 1;
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _controller.removeListener(_updateThumb);
    // تغییر: فقط کنترلر را دیسپوز کنیم اگر خودمان ساخته‌ایم
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_shouldShowOverlay) {
      // on mobile and user doesn't want showOnMobile => just show content
      return SingleChildScrollView(
        scrollDirection: widget.axis,
        controller: _controller,
        child: widget.child,
      );
    }

    final isVertical = widget.axis == Axis.vertical;
    final crossThickness = isVertical
        ? widget.verticalThickness
        : widget.horizontalThickness;

    return LayoutBuilder(
      builder: (_, constraints) {
        final viewportMainSize = isVertical
            ? constraints.maxHeight
            : constraints.maxWidth;
        final arrowSpace = widget.showArrowButtons
            ? (widget.arrowButtonSize * 2)
            : 0;
        final trackSize = (viewportMainSize - arrowSpace).clamp(
          0.0,
          double.infinity,
        );

        return Stack(
          children: [
            // content
            SingleChildScrollView(
              scrollDirection: widget.axis,
              controller: _controller,
              child: widget.child,
            ),

            // overlay
            Positioned(
              right: isVertical ? null : 4,
              top: isVertical ? 0 : null,
              bottom: isVertical ? 0 : null,
              left: isVertical ? 4 : null,
              child: AnimatedOpacity(
                duration: Duration(
                  milliseconds: (widget.fadeDurationSeconds * 1000).toInt(),
                ),
                opacity: widget.alwaysVisible ? 1 : _opacity,
                child: MouseRegion(
                  onEnter: (_) {
                    setState(() {
                      _hovering = true;
                      _opacity = 1;
                    });
                  },
                  onExit: (_) {
                    setState(() {
                      _hovering = false;
                      if (!widget.alwaysVisible) _opacity = 0;
                    });
                  },
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTapDown: (_) => _ensureVisible(),
                    child: isVertical
                        ? _buildVertical(trackSize, crossThickness)
                        : _buildHorizontal(trackSize, crossThickness),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
Widget _buildVertical(double trackSize, double width) {
  final arrow = widget.showArrowButtons;
  final topButton =
      arrow ? _arrowButton(Icons.keyboard_arrow_up, () => _scrollBy(-60)) : SizedBox(height: 0);
  final bottomButton =
      arrow ? _arrowButton(Icons.keyboard_arrow_down, () => _scrollBy(60)) : SizedBox(height: 0);

  final colors = ThemeController().isDarkMode ? darkColors : lightColors;
  bool isActive = _hovering || _dragActive;

  return SizedBox(
    width: width,
    height: trackSize + (arrow ? widget.arrowButtonSize * 2 : 0),
    child: Column(
      children: [
        if (arrow) topButton,
        Expanded(
          child: LayoutBuilder(builder: (_, box) {
            final available = box.maxHeight;
            final movable = (available - _thumbExtent).clamp(0.0, double.infinity);

            return GestureDetector(
              onVerticalDragStart: (_) {
                _dragActive = true;
                _ensureVisible();
              },
              onVerticalDragUpdate: (details) {
                final delta = details.delta.dy;
                final newThumbTop = (_thumbOffset + delta).clamp(0.0, movable);
                _jumpToFromThumb(newThumbTop, available);
              },
              onVerticalDragEnd: (_) => _dragActive = false,
              child: Stack(
                children: [
                  // TRACK (Windows-style)
                  Container(
                    width: width,
                    height: available,
                    decoration: BoxDecoration(
                      color: colors.mainBackground.withAlpha(25), // خیلی ملایم
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),

                  // THUMB (Windows-style)
                  Positioned(
                    top: _thumbOffset,
                    left: 0,
                    child: Container(
                      width: width,
                      height: _thumbExtent,
                      decoration: BoxDecoration(
                        color: isActive
                            ? colors.hover
                            : colors.mainText.withAlpha(64),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: colors.border.withAlpha(102),
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
        if (arrow) bottomButton,
      ],
    ),
  );
}


Widget _buildHorizontal(double trackSize, double height) {
  final arrow = widget.showArrowButtons;
  final leftButton =
      arrow ? _arrowButton(Icons.keyboard_arrow_left, () => _scrollBy(-60)) : SizedBox.shrink();
  final rightButton =
      arrow ? _arrowButton(Icons.keyboard_arrow_right, () => _scrollBy(60)) : SizedBox.shrink();

  final colors = ThemeController().isDarkMode ? darkColors : lightColors;
  bool isActive = _hovering || _dragActive;

  return SizedBox(
    height: height,
    width: trackSize + (arrow ? widget.arrowButtonSize * 2 : 0),
    child: Row(
      children: [
        if (arrow) leftButton,
        Expanded(
          child: LayoutBuilder(builder: (_, box) {
            final available = box.maxWidth;
            final movable = (available - _thumbExtent).clamp(0.0, double.infinity);

            return GestureDetector(
              onHorizontalDragStart: (_) {
                _dragActive = true;
                _ensureVisible();
              },
              onHorizontalDragUpdate: (details) {
                final delta = details.delta.dx;
                final newOffset = (_thumbOffset + delta).clamp(0.0, movable);
                _jumpToFromThumb(newOffset, available);
              },
              onHorizontalDragEnd: (_) => _dragActive = false,
              child: Stack(children: [
                // TRACK
                Container(
                  width: available,
                  height: height,
                  decoration: BoxDecoration(
                    color: colors.mainBackground.withAlpha(25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),

                // THUMB
                Positioned(
                  left: _thumbOffset,
                  top: 0,
                  child: Container(
                    width: _thumbExtent,
                    height: height,
                    decoration: BoxDecoration(
                      color: isActive
                          ? colors.hover
                          : colors.mainText.withAlpha(64),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: colors.border.withAlpha(102),
                        width: 1,
                      ),
                    ),
                  ),
                )
              ]),
            );
          }),
        ),
        if (arrow) rightButton,
      ],
    ),
  );
}




  Widget _arrowButton(IconData icon, VoidCallback onTap, {double? size}) {
    final s = size ?? widget.arrowButtonSize;
    return InkWell(
      onTap: () {
        onTap();
        _ensureVisible();
      },
      child: SizedBox(
        width: widget.axis == Axis.vertical ? s : s,
        height: widget.axis == Axis.vertical ? s : s,
        child: Icon(icon, size: s * 0.8,color:ThemeHelper.icon(context),),
      ),
    );
  }
}