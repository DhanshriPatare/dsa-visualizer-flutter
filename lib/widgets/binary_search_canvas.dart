import 'package:flutter/material.dart';
import '../domain/models.dart';
import '../theme/colors.dart';

class BinarySearchCanvas extends StatelessWidget {
  final VisualizationState state;
  const BinarySearchCanvas({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 200,
      child: CustomPaint(painter: _BSPainter(state: state)),
    );
  }
}

class _BSPainter extends CustomPainter {
  final VisualizationState state;
  _BSPainter({required this.state});

  @override
  void paint(Canvas canvas, Size size) {
    final arr = state.array;
    if (arr.isEmpty) return;
    final n = arr.length;
    const pointerZone = 36.0;
    const labelZone = 22.0;
    const cellSpacing = 4.0;
    final cellWidth = (size.width - cellSpacing * (n - 1)) / n;
    final cellHeight = size.height - pointerZone - labelZone;

    final left = state.pointers['left'];
    final mid = state.pointers['mid'];
    final right = state.pointers['right'];

    for (var i = 0; i < n; i++) {
      final x = i * (cellWidth + cellSpacing);
      final isElim = state.eliminated.contains(i);
      final isMid = mid == i;
      final isLeft = left == i;
      final isRight = right == i;

      Color bgColor;
      if (isMid && state.eliminated.length < n) {
        bgColor = sortPointer.withOpacity(0.9);
      } else if (isElim) {
        bgColor = sortEliminated.withOpacity(0.4);
      } else if (isLeft || isRight) {
        bgColor = sortComparing.withOpacity(0.6);
      } else {
        bgColor = sortDefault.withOpacity(0.8);
      }

      Color outline = Colors.transparent;
      if (isMid) {
        outline = sortPointer;
      } else if (isLeft || isRight) {
        outline = sortComparing;
      } else if (isElim) {
        outline = Colors.grey.withOpacity(0.3);
      }

      final cellRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, pointerZone, cellWidth, cellHeight),
        const Radius.circular(6),
      );
      canvas.drawRRect(cellRect, Paint()..color = bgColor);

      if (outline != Colors.transparent) {
        final outlineRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 1.5, pointerZone - 1.5, cellWidth + 3, cellHeight + 3),
          const Radius.circular(7),
        );
        canvas.drawRRect(
          outlineRect,
          Paint()
            ..color = outline
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      }

      final valColor = isElim ? Colors.grey.withOpacity(0.5) : Colors.white;
      final valTp = TextPainter(
        text: TextSpan(
          text: '${arr[i]}',
          style: TextStyle(
            color: valColor,
            fontSize: cellWidth > 36 ? 13 : 10,
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      valTp.paint(
        canvas,
        Offset(
          x + cellWidth / 2 - valTp.width / 2,
          pointerZone + cellHeight / 2 - valTp.height / 2,
        ),
      );

      if (cellWidth > 18) {
        final idxTp = TextPainter(
          text: TextSpan(
            text: '$i',
            style: const TextStyle(
                color: Colors.grey, fontSize: 9, fontFamily: 'monospace'),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        idxTp.paint(
            canvas,
            Offset(x + cellWidth / 2 - idxTp.width / 2,
                pointerZone + cellHeight + 4));
      }
    }

    void drawPointerLabel(int? i, String label, Color color) {
      if (i == null || i < 0) return;
      final cx = i * (cellWidth + cellSpacing) + cellWidth / 2;
      final tp = TextPainter(
        text: TextSpan(
            text: label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontFamily: 'monospace',
              fontWeight: FontWeight.w900,
            )),
        textDirection: TextDirection.ltr,
      )..layout();
      final tx = cx - tp.width / 2;
      final ty = pointerZone - tp.height - 4;
      tp.paint(canvas, Offset(tx, ty));
      canvas.drawLine(
        Offset(cx, pointerZone - 4),
        Offset(cx, ty + tp.height),
        Paint()
          ..color = color.withOpacity(0.7)
          ..strokeWidth = 2,
      );
    }

    drawPointerLabel(left, 'L', sortComparing);
    drawPointerLabel(right, 'R', sortComparing);
    drawPointerLabel(mid, 'M', sortPointer);
  }

  @override
  bool shouldRepaint(covariant _BSPainter old) => true;
}
