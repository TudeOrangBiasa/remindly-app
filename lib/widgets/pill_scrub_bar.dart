import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:remindly_app/theme/tokens.dart';

class PillScrubBar extends StatefulWidget {
  const new({
    required this.itemCount,
    required this.selectedIndex,
    required this.onSelected,
    required this.pillBuilder,
    required this.itemBuilder,
    super.key,
  });

  final int itemCount;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget Function(BuildContext context, {required bool scrubbing})
  pillBuilder;
  final Widget Function(
    BuildContext context,
    int index, {
    required bool activeVisual,
    required bool showSlotPill,
  })
  itemBuilder;

  static const Curve snapCurve = Cubic(0.2, 0.9, 0.3, 1);

  @override
  State<PillScrubBar> createState() => _PillScrubBarState();
}

class _PillScrubBarState extends State<PillScrubBar> {
  bool _scrubbing = false;
  bool _settling = false;
  Offset? _asal;
  int _hoveredIndex = 0;
  double _normalized = 0;
  double _settleFrom = 0;
  double _settleTo = 0;

  double _slotNormalized(int index) {
    if (widget.itemCount <= 1) return 0.5;
    return (index / (widget.itemCount - 1)).clamp(0, 1);
  }

  int _hitIndex(double dx, double width) {
    if (width <= 0 || widget.itemCount <= 1) return 0;
    return ((dx / width) * widget.itemCount).floor().clamp(
      0,
      widget.itemCount - 1,
    );
  }

  double _clampedNormalized(double dx, double width) {
    if (width <= 0 || widget.itemCount <= 1) return 0.5;
    final slotWidth = width / widget.itemCount;
    final usable = width - slotWidth;
    if (usable <= 0) return 0.5;
    final clampedX = dx.clamp(slotWidth / 2, width - slotWidth / 2);
    return ((clampedX - slotWidth / 2) / usable).clamp(0, 1);
  }

  void _startScrub(double dx, double width) {
    if (widget.itemCount <= 1) return;
    unawaited(HapticFeedback.lightImpact());
    final hovered = _hitIndex(dx, width);
    setState(() {
      _scrubbing = true;
      _settling = false;
      _hoveredIndex = hovered;
      _normalized = _clampedNormalized(dx, width);
    });
  }

  void _updateScrub(double dx, double width) {
    if (!_scrubbing || widget.itemCount <= 1) return;
    final hovered = _hitIndex(dx, width);
    final nextNormalized = _clampedNormalized(dx, width);
    if (hovered != _hoveredIndex) {
      unawaited(HapticFeedback.selectionClick());
    }
    setState(() {
      _hoveredIndex = hovered;
      _normalized = nextNormalized;
    });
  }

  void _commitScrub() {
    if (!_scrubbing) return;
    final target = _hoveredIndex;
    final targetNorm = _slotNormalized(target);
    setState(() {
      _scrubbing = false;
      _settling = true;
      _settleFrom = _normalized;
      _settleTo = targetNorm;
    });
    if (target != widget.selectedIndex) {
      widget.onSelected(target);
    }
  }

  void _cancelScrub() {
    if (!_scrubbing) return;
    final targetNorm = _slotNormalized(widget.selectedIndex);
    setState(() {
      _scrubbing = false;
      _settling = true;
      _settleFrom = _normalized;
      _settleTo = targetNorm;
      _hoveredIndex = widget.selectedIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeVisualIndex = _scrubbing ? _hoveredIndex : widget.selectedIndex;
    final showFloatingPill = _scrubbing || _settling;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (event) => _asal = event.localPosition,
          onPointerMove: (event) {
            final asal = _asal;
            if (asal == null) return;
            final delta = event.localPosition - asal;
            if (!_scrubbing) {
              if (delta.distance < kTouchSlop) return;
              if (delta.dx.abs() < delta.dy.abs()) {
                _asal = null;
                return;
              }
              _startScrub(event.localPosition.dx, width);
              return;
            }
            _updateScrub(event.localPosition.dx, width);
          },
          onPointerUp: (_) {
            if (_scrubbing) _commitScrub();
            _asal = null;
          },
          onPointerCancel: (_) {
            if (_scrubbing) _cancelScrub();
            _asal = null;
          },
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              if (showFloatingPill && _settling)
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: _settleFrom, end: _settleTo),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : AppTokens.motionFast,
                  curve: PillScrubBar.snapCurve,
                  onEnd: () {
                    if (!mounted || _scrubbing) return;
                    setState(() => _settling = false);
                  },
                  builder: (context, value, child) {
                    return _FloatingPillSlot(
                      normalized: value,
                      itemCount: widget.itemCount,
                      scrubbing: false,
                      child: child!,
                    );
                  },
                  child: widget.pillBuilder(context, scrubbing: false),
                )
              else if (showFloatingPill)
                _FloatingPillSlot(
                  normalized: _normalized,
                  itemCount: widget.itemCount,
                  scrubbing: true,
                  child: widget.pillBuilder(context, scrubbing: true),
                ),
              Row(
                children: [
                  for (var i = 0; i < widget.itemCount; i++)
                    Expanded(
                      child: widget.itemBuilder(
                        context,
                        i,
                        activeVisual: i == activeVisualIndex,
                        showSlotPill:
                            !showFloatingPill && i == widget.selectedIndex,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FloatingPillSlot extends StatelessWidget {
  const new({
    required this.normalized,
    required this.itemCount,
    required this.scrubbing,
    required this.child,
  });

  final double normalized;
  final int itemCount;
  final bool scrubbing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final alignX = itemCount <= 1 ? 0.0 : -1.0 + 2.0 * normalized;
    final redupGerak = MediaQuery.disableAnimationsOf(context);
    return Align(
      alignment: Alignment(alignX, 0),
      child: FractionallySizedBox(
        widthFactor: 1 / itemCount,
        child: AnimatedScale(
          scale: scrubbing && !redupGerak ? 1.05 : 1.0,
          duration: redupGerak ? Duration.zero : AppTokens.motionFast,
          curve: PillScrubBar.snapCurve,
          child: child,
        ),
      ),
    );
  }
}
