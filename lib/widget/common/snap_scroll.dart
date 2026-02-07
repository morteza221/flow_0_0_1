import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class SnapScroll extends StatefulWidget {
  final int itemCount;
  final Widget Function(BuildContext, int) itemBuilder;
  final double itemSpacing;
  final double speedFactor;
  final Duration snapDuration;
  final Curve snapCurve;
  final EdgeInsets padding;
  final bool snapEnabled;
  final ScrollPhysics? physics;
  final ScrollController? controller;
  final bool enableMouseWheel;
  final double mouseWheelSensitivity;
  final DragStartBehavior dragStartBehavior;
    final double? thickness;

  // پارامترهای اسکرول‌بار
  final bool showScrollbar;
  final bool scrollbarInteractive;
  
  // پارامترهای جدید برای auto-scroll هنگام درگ خارج از مرزها
  final bool enableEdgeAutoScroll;
  final double edgeAutoScrollThreshold;
  final double edgeAutoScrollSpeed;

  const SnapScroll({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.itemSpacing = 8.0,
    this.speedFactor = 0.5,
    this.snapDuration = const Duration(milliseconds: 400),
    this.snapCurve = Curves.easeOutCubic,
    this.padding = EdgeInsets.zero,
    this.snapEnabled = true,
    this.physics,
    this.controller,
    this.enableMouseWheel = true,
    this.mouseWheelSensitivity = 1.0,
    this.dragStartBehavior = DragStartBehavior.start,
    this.showScrollbar = true,
    this.scrollbarInteractive = true,
    this.enableEdgeAutoScroll = true,
    this.edgeAutoScrollThreshold = 50.0,
    this.edgeAutoScrollSpeed = 20.0, this.thickness, // افزایش سرعت برای تست
  });

  @override
  State<SnapScroll> createState() => _SnapScrollState();
}

class _SnapScrollState extends State<SnapScroll> {
  late ScrollController _scrollController;
  bool _isDragging = false;
  final List<GlobalKey> _itemKeys = [];
  double _itemExtent = 0;
  List<double> itemPositions = [];
  
  // متغیرهای جدید برای auto-scroll
  Timer? _autoScrollTimer;
  bool _isAutoScrolling = false;
  double _autoScrollSpeed = 0.0;
  GlobalKey _containerKey = GlobalKey();
  RenderBox? _containerRenderBox;

  @override
  void initState() {
    super.initState();
    _scrollController = widget.controller ?? ScrollController();
    
    _itemKeys.clear();
    for (int i = 0; i < widget.itemCount; i++) {
      _itemKeys.add(GlobalKey());
    }
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateItemExtent();
      _calculateItemPositions();
    });
  }

  @override
  void didUpdateWidget(covariant SnapScroll oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.itemCount != oldWidget.itemCount) {
      _itemKeys.clear();
      for (int i = 0; i < widget.itemCount; i++) {
        _itemKeys.add(GlobalKey());
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _calculateItemExtent();
        _calculateItemPositions();
      });
    }
  }

  @override
  void dispose() {
    _stopAutoScroll();
    if (widget.controller == null) {
      _scrollController.dispose();
    }
    super.dispose();
  }

  void _calculateItemExtent() {
    if (_itemKeys.isEmpty || _itemKeys[0].currentContext == null) return;

    final renderBox = _itemKeys[0].currentContext!.findRenderObject() as RenderBox;
    setState(() {
      _itemExtent = renderBox.size.width + widget.itemSpacing;
    });
  }

  void _calculateItemPositions() {
    if (_itemExtent == 0 || _itemKeys.isEmpty) return;

    itemPositions.clear();
    for (int i = 0; i < widget.itemCount; i++) {
      itemPositions.add(i * _itemExtent);
    }
  }

  int _findClosestItemIndex() {
    final offset = _scrollController.offset;
    final viewportExtent = _scrollController.position.viewportDimension;
    final centerPosition = offset + (viewportExtent / 2);
    final maxScroll = _scrollController.position.maxScrollExtent;

    if (offset >= maxScroll - 10) {
      return widget.itemCount - 1;
    }

    double minDistance = double.infinity;
    int closestIndex = 0;

    for (int i = 0; i < itemPositions.length; i++) {
      final itemCenter = itemPositions[i] + (_itemExtent / 2);
      final distance = (itemCenter - centerPosition).abs();

      if (distance < minDistance) {
        minDistance = distance;
        closestIndex = i;
      }
    }

    return closestIndex;
  }

  void _snapToClosestItemEnhanced() {
    if (!_scrollController.hasClients || _itemExtent == 0) return;

    final closestIndex = _findClosestItemIndex();
    final viewportExtent = _scrollController.position.viewportDimension;
    final maxScroll = _scrollController.position.maxScrollExtent;

    double targetOffset;

    final itemStart = itemPositions[closestIndex];
    final itemEnd = itemStart + _itemExtent;
    final currentOffset = _scrollController.offset;

    if (itemStart >= currentOffset && itemEnd <= currentOffset + viewportExtent) {
      return;
    }

    if (closestIndex == 0) {
      targetOffset = 0;
    } else if (closestIndex == widget.itemCount - 1) {
      if (itemEnd - viewportExtent <= maxScroll) {
        targetOffset = itemEnd - viewportExtent;
      } else {
        targetOffset = itemStart;
      }
    } else {
      final itemCenter = itemStart + (_itemExtent / 2);
      targetOffset = itemCenter - (viewportExtent / 2);
    }

    final clampedOffset = targetOffset.clamp(0, maxScroll);

    _scrollController.animateTo(
      clampedOffset.toDouble(),
      duration: widget.snapDuration,
      curve: widget.snapCurve,
    );
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is PointerScrollEvent && widget.enableMouseWheel) {
      final delta = event.scrollDelta.dx;
      
      final sensitivity = widget.mouseWheelSensitivity * 1.0;
      final newOffset = _scrollController.offset - (delta * sensitivity);
      
      final maxScroll = _scrollController.position.maxScrollExtent;
      final clampedOffset = newOffset.clamp(0.0, maxScroll);
      
      _scrollController.jumpTo(clampedOffset);
      
      if (widget.snapEnabled) {
        Future.delayed(const Duration(milliseconds: 100), _snapToClosestItemEnhanced);
      }
    }
  }

  // متد جدید: بررسی موقعیت موس برای auto-scroll
  void _checkForAutoScroll(Offset globalPosition) {
    if (!widget.enableEdgeAutoScroll) return;

    // اگر هنوز container render box را نداریم، آن را به دست آوریم
    if (_containerRenderBox == null && _containerKey.currentContext != null) {
      _containerRenderBox = _containerKey.currentContext!.findRenderObject() as RenderBox;
    }

    if (_containerRenderBox == null) return;

    // تبدیل موقعیت global به موقعیت local در container
    final localPosition = _containerRenderBox!.globalToLocal(globalPosition);
    final containerSize = _containerRenderBox!.size;

    // بررسی آیا موس خارج از محدوده container است
    if (localPosition.dx < 0) {
      // موس در سمت چپ container است - اسکرول به چپ
      final distance = localPosition.dx.abs();
      _startAutoScroll(-widget.edgeAutoScrollSpeed * (1.0 + (distance / 100.0)));
    } else if (localPosition.dx > containerSize.width) {
      // موس در سمت راست container است - اسکرول به راست
      final distance = localPosition.dx - containerSize.width;
      _startAutoScroll(widget.edgeAutoScrollSpeed * (1.0 + (distance / 100.0)));
    } else {
      // موس داخل container است - توقف auto-scroll
      _stopAutoScroll();
    }
  }

  // متد جدید: شروع auto-scroll
  void _startAutoScroll(double speed) {
    if (_autoScrollSpeed == speed && _isAutoScrolling) return;

    _stopAutoScroll();
    
    _autoScrollSpeed = speed;
    _isAutoScrolling = true;
    
    _autoScrollTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (!_isDragging || _autoScrollSpeed == 0 || !_scrollController.hasClients) {
        _stopAutoScroll();
        return;
      }

      final newOffset = _scrollController.offset + (_autoScrollSpeed * widget.speedFactor);
      final maxScroll = _scrollController.position.maxScrollExtent;
      final clampedOffset = newOffset.clamp(0.0, maxScroll);

      _scrollController.jumpTo(clampedOffset);
    });
  }

  // متد جدید: توقف auto-scroll
  void _stopAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;
    _isAutoScrolling = false;
    _autoScrollSpeed = 0.0;
  }

  // ساخت ویجت اسکرول محتوا
  Widget _buildScrollContent() {
    return Listener(
      onPointerSignal: _handlePointerSignal,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        
        onPanStart: (details) {
          setState(() => _isDragging = true);
          _stopAutoScroll();
        },
        
        onPanUpdate: (details) {
          if (_isDragging) {
            // درگ نرمال
            final delta = details.delta.dx;
            
            final newOffset = _scrollController.offset + (delta * widget.speedFactor);
            
            final maxScroll = _scrollController.position.maxScrollExtent;
            final clampedOffset = newOffset.clamp(0.0, maxScroll);
            
            _scrollController.jumpTo(clampedOffset);

            // بررسی برای auto-scroll اگر موس به کناره‌ها رفته
            if (widget.enableEdgeAutoScroll) {
              final globalPosition = details.globalPosition;
              _checkForAutoScroll(globalPosition);
            }
          }
        },
        
        onPanEnd: (_) {
          setState(() => _isDragging = false);
          _stopAutoScroll();
          if (widget.snapEnabled) {
            _snapToClosestItemEnhanced();
          }
        },
        
        onPanCancel: () {
          setState(() => _isDragging = false);
          _stopAutoScroll();
        },
        
        child: Container(
          key: _containerKey,
          child: ListView.builder(
            controller: _scrollController,
            physics: widget.physics ?? const ClampingScrollPhysics(),
            itemCount: widget.itemCount,
            scrollDirection: Axis.horizontal,
            padding: widget.padding,
            dragStartBehavior: widget.dragStartBehavior,
            itemBuilder: (context, index) {
              return Container(
                margin: EdgeInsets.symmetric(horizontal: widget.itemSpacing / 2),
                key: _itemKeys[index],
                child: widget.itemBuilder(context, index),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateItemExtent();
      _calculateItemPositions();
    });

    final content = Directionality(
      textDirection: TextDirection.rtl,
      child: _buildScrollContent(),
    );

    if (widget.showScrollbar) {
      return Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        trackVisibility: false,
        thickness:widget.thickness?? 14.0,
        radius: const Radius.circular(4.0),
        interactive: widget.scrollbarInteractive,
        child: content,
      );
    }

    return content;
  }
}