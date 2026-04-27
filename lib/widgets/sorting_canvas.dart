import 'package:flutter/material.dart';
import '../domain/models.dart';
import '../theme/colors.dart';

class SortingCanvas extends StatelessWidget {
  final VisualizationState state;
  const SortingCanvas({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 220,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 1, end: 1),
        duration: const Duration(milliseconds: 1),
        builder: (_, __, ___) => CustomPaint(
          painter: _SortingPainter(state: state),
        ),
      ),
    );
  }
}

class _SortingPainter extends CustomPainter {
  final VisualizationState state;
  _SortingPainter({required this.state});

  @override
  void paint(Canvas canvas, Size size) {
    final array = state.array;
    if (array.isEmpty) return;
    final n = array.length;
    final maxVal = array.reduce((a, b) => a > b ? a : b).toDouble().clamp(1, double.infinity).toDouble();
    const labelZone = 22.0;
    const barSpacing = 4.0;
    final availableHeight = size.height - labelZone - 8;
    final barWidth = (size.width - barSpacing * (n - 1)) / n;

    for (var i = 0; i < n; i++) {
      final colorKey = getElementColorKey(i, state);
      final barColor = _colorFor(colorKey);
      final fraction = array[i] / maxVal;
      final barHeight = fraction * availableHeight;
      final x = i * (barWidth + barSpacing);
      final y = size.height - labelZone - barHeight;

      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, barWidth, barHeight),
        const Radius.circular(4),
      );
      canvas.drawRRect(rrect, Paint()..color = barColor);

      // Value label
      final label = '${array[i]}';
      final inside = barWidth > 28;
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: barHeight > 18 ? Colors.white.withOpacity(0.9) : barColor,
            fontFamily: 'monospace',
            fontSize: inside ? 10 : 8,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final textX = x + barWidth / 2 - tp.width / 2;
      if (barHeight > tp.height + 6) {
        tp.paint(canvas, Offset(textX, y + 4));
      } else {
        tp.paint(canvas, Offset(textX, (y - tp.height - 2).clamp(0, size.height)));
      }

      if (barWidth > 18) {
        final idxTp = TextPainter(
          text: TextSpan(
            text: '$i',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 9,
              fontFamily: 'monospace',
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        idxTp.paint(canvas,
            Offset(x + barWidth / 2 - idxTp.width / 2, size.height - labelZone + 4));
      }

      if (colorKey == ElementColorKey.comparing ||
          colorKey == ElementColorKey.swapping) {
        final ringRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 2, y - 2, barWidth + 4, barHeight + 4),
          const Radius.circular(5),
        );
        canvas.drawRRect(
          ringRect,
          Paint()
            ..color = barColor.withOpacity(0.5)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }

    // Baseline
    canvas.drawLine(
      Offset(0, size.height - labelZone),
      Offset(size.width, size.height - labelZone),
      Paint()
        ..color = Colors.grey.withOpacity(0.25)
        ..strokeWidth = 1,
    );
  }

  Color _colorFor(ElementColorKey key) => switch (key) {
        ElementColorKey.defaultColor => sortDefault,
        ElementColorKey.comparing => sortComparing,
        ElementColorKey.swapping => sortSwapping,
        ElementColorKey.sorted => sortSorted,
        ElementColorKey.pointer => sortPointer,
        ElementColorKey.found => sortFound,
        ElementColorKey.eliminated => sortEliminated,
        ElementColorKey.active => sortActive,
      };

  @override
  bool shouldRepaint(covariant _SortingPainter old) => true;
}
