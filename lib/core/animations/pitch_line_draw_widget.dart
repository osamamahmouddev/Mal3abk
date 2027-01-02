import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../styles/app_colors.dart';
import 'app_animations.dart';

/// Draws the halfway line, centre circle and penalty areas as a reveal cue.
class PitchLineDraw extends StatefulWidget {
  const PitchLineDraw({super.key, this.width = 220, this.height = 120});

  final double width;
  final double height;

  @override
  State<PitchLineDraw> createState() => _PitchLineDrawState();
}

class _PitchLineDrawState extends State<PitchLineDraw>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: AppAnimations.slow,
  );
  late final PitchLinePainter _painter = PitchLinePainter(progress: _progress);

  @override
  void initState() {
    super.initState();
    _progress.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppAnimations.isReduced(context)) {
      _progress.value = 1;
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: SizedBox(
      width: widget.width.w,
      height: widget.height.h,
      child: CustomPaint(painter: _painter),
    ),
  );
}

class PitchLinePainter extends CustomPainter {
  PitchLinePainter({required this.progress}) : super(repaint: progress);

  final Animation<double> progress;
  final Paint _linePaint = Paint()
    ..color = AppColors.white
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..strokeCap = StrokeCap.round;
  final Paint _fieldPaint = Paint()..color = AppColors.pitchGreen;
  Size? _cachedSize;
  Path? _cachedLines;
  List<PathMetric>? _cachedMetrics;
  double _totalLength = 0;

  Path _lines(Size size) {
    if (_cachedSize == size && _cachedLines != null) return _cachedLines!;
    final w = size.width;
    final h = size.height;
    _cachedSize = size;
    _cachedLines = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(1, 1, w - 2, h - 2),
          const Radius.circular(8),
        ),
      )
      ..moveTo(w / 2, 1)
      ..lineTo(w / 2, h - 1)
      ..addOval(Rect.fromCircle(center: Offset(w / 2, h / 2), radius: h * .18))
      ..addRect(Rect.fromLTWH(1, h * .25, w * .16, h * .5))
      ..addRect(Rect.fromLTWH(w * .84 - 1, h * .25, w * .16, h * .5));
    _cachedMetrics = _cachedLines!.computeMetrics().toList(growable: false);
    _totalLength = _cachedMetrics!.fold<double>(
      0,
      (sum, metric) => sum + metric.length,
    );
    return _cachedLines!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
      _fieldPaint,
    );
    final lines = _lines(size);
    if (progress.value >= 1) {
      canvas.drawPath(lines, _linePaint);
      return;
    }
    var remaining =
        _totalLength * AppAnimations.standard.transform(progress.value);
    for (final metric in _cachedMetrics!) {
      if (remaining <= 0) break;
      final length = remaining.clamp(0.0, metric.length);
      canvas.drawPath(metric.extractPath(0, length), _linePaint);
      remaining -= metric.length;
    }
  }

  @override
  bool shouldRepaint(covariant PitchLinePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
