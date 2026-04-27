import 'package:flutter/material.dart';
import '../domain/models.dart';
import '../theme/colors.dart';

class StackCanvas extends StatelessWidget {
  final VisualizationState state;
  final bool isQueue;
  const StackCanvas({super.key, required this.state, required this.isQueue});

  @override
  Widget build(BuildContext context) {
    if (isQueue) {
      return SizedBox(
        width: double.infinity,
        height: 200,
        child: CustomPaint(painter: _QueuePainter(state: state)),
      );
    }
    return SizedBox(
      width: 180,
      height: 260,
      child: CustomPaint(painter: _StackPainter(state: state)),
    );
  }
}

class _StackPainter extends CustomPainter {
  final VisualizationState state;
  _StackPainter({required this.state});

  @override
  void paint(Canvas canvas, Size size) {
    final items = state.stack;
    final activeIdx = state.activeStackIndex;
    final boxW = size.width * 0.65;
    const boxH = 38.0;
    const spacing = 6.0;
    final startX = (size.width - boxW) / 2;
    const maxVisible = 6;

    // Container border
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(startX - 2, 20, boxW + 4, size.height - 60),
        const Radius.circular(8),
      ),
      Paint()
        ..color = Colors.grey.withOpacity(0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final titleTp = TextPainter(
      text: TextSpan(
          text: 'STACK',
          style: TextStyle(
              color: Colors.grey.withOpacity(0.5),
              fontFamily: 'monospace',
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 2)),
      textDirection: TextDirection.ltr,
    )..layout();
    titleTp.paint(canvas, Offset((size.width - titleTp.width) / 2, 4));

    final bottomTp = TextPainter(
      text: TextSpan(
          text: 'BOTTOM',
          style: TextStyle(
              color: Colors.grey.withOpacity(0.4),
              fontFamily: 'monospace',
              fontSize: 9)),
      textDirection: TextDirection.ltr,
    )..layout();
    bottomTp.paint(canvas,
        Offset((size.width - bottomTp.width) / 2, size.height - 20));

    final visible =
        items.length <= maxVisible ? items : items.sublist(items.length - maxVisible);
    final startY = size.height - 52 - (visible.length - 1) * (boxH + spacing);

    for (var vi = 0; vi < visible.length; vi++) {
      final realIdx = items.length - visible.length + vi;
      final y = startY + vi * (boxH + spacing);
      final isActive = realIdx == activeIdx;
      final isTop = realIdx == items.length - 1;

      Color bg;
      if (isActive && state.phase == AlgorithmPhase.pushing) {
        bg = sortFound.withOpacity(0.8);
      } else if (isActive && state.phase == AlgorithmPhase.popping) {
        bg = sortSwapping.withOpacity(0.8);
      } else if (isTop) {
        bg = sortActive.withOpacity(0.85);
      } else {
        bg = sortDefault.withOpacity(0.75);
      }

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(startX, y, boxW, boxH),
          const Radius.circular(8),
        ),
        Paint()..color = bg,
      );

      if (isActive || isTop) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(startX - 2, y - 2, boxW + 4, boxH + 4),
            const Radius.circular(9),
          ),
          Paint()
            ..color = bg.withOpacity(0.6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }

      final valTp = TextPainter(
        text: TextSpan(
            text: '${visible[vi]}',
            style: const TextStyle(
                color: Colors.white,
                fontFamily: 'monospace',
                fontSize: 14,
                fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr,
      )..layout();
      valTp.paint(canvas,
          Offset(startX + boxW / 2 - valTp.width / 2, y + boxH / 2 - valTp.height / 2));

      if (isTop) {
        final topTp = TextPainter(
          text: TextSpan(
              text: '← TOP',
              style: TextStyle(
                  color: sortActive.withOpacity(0.8),
                  fontFamily: 'monospace',
                  fontSize: 10,
                  fontWeight: FontWeight.bold)),
          textDirection: TextDirection.ltr,
        )..layout();
        topTp.paint(canvas, Offset(startX + boxW + 6, y + boxH / 2 - topTp.height / 2));
      }
    }

    if (items.isEmpty) {
      final emptyTp = TextPainter(
        text: TextSpan(
            text: 'empty',
            style: TextStyle(
                color: Colors.grey.withOpacity(0.4),
                fontFamily: 'monospace',
                fontSize: 13)),
        textDirection: TextDirection.ltr,
      )..layout();
      emptyTp.paint(canvas,
          Offset((size.width - emptyTp.width) / 2, size.height / 2 - emptyTp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _StackPainter old) => true;
}

class _QueuePainter extends CustomPainter {
  final VisualizationState state;
  _QueuePainter({required this.state});

  @override
  void paint(Canvas canvas, Size size) {
    final items = state.stack;
    final activeIdx = state.activeStackIndex;
    const boxH = 52.0;
    const spacing = 8.0;
    const maxVisible = 7;
    final boxW = ((size.width - 40) / maxVisible) - spacing;
    final startY = (size.height - boxH) / 2;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(18, startY - 8, size.width - 36, boxH + 16),
        const Radius.circular(12),
      ),
      Paint()
        ..color = Colors.grey.withOpacity(0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final frontTp = TextPainter(
      text: TextSpan(
          text: 'FRONT',
          style: TextStyle(
              color: sortComparing.withOpacity(0.7),
              fontFamily: 'monospace',
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 1)),
      textDirection: TextDirection.ltr,
    )..layout();
    frontTp.paint(canvas, Offset(22, startY - 20));

    final rearTp = TextPainter(
      text: TextSpan(
          text: 'REAR',
          style: TextStyle(
              color: sortPointer.withOpacity(0.7),
              fontFamily: 'monospace',
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 1)),
      textDirection: TextDirection.ltr,
    )..layout();
    rearTp.paint(canvas, Offset(size.width - rearTp.width - 22, startY - 20));

    final visible = items.length <= maxVisible ? items : items.sublist(0, maxVisible);
    final totalW = visible.length * (boxW + spacing) - spacing;
    final startX = (size.width - totalW) / 2;

    for (var vi = 0; vi < visible.length; vi++) {
      final x = startX + vi * (boxW + spacing);
      final isFront = vi == 0;
      final isRear = vi == visible.length - 1;
      final isActive = vi == activeIdx;

      Color bg;
      if (isActive && state.phase == AlgorithmPhase.pushing) {
        bg = sortFound.withOpacity(0.85);
      } else if (isActive && state.phase == AlgorithmPhase.popping) {
        bg = sortSwapping.withOpacity(0.85);
      } else if (isFront) {
        bg = sortComparing.withOpacity(0.8);
      } else if (isRear) {
        bg = sortPointer.withOpacity(0.7);
      } else {
        bg = sortDefault.withOpacity(0.7);
      }

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, startY, boxW, boxH),
          const Radius.circular(8),
        ),
        Paint()..color = bg,
      );

      if (isActive) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x - 2, startY - 2, boxW + 4, boxH + 4),
            const Radius.circular(9),
          ),
          Paint()
            ..color = bg.withOpacity(0.5)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }

      final valTp = TextPainter(
        text: TextSpan(
            text: '${visible[vi]}',
            style: TextStyle(
                color: Colors.white,
                fontFamily: 'monospace',
                fontSize: boxW > 36 ? 13 : 10,
                fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr,
      )..layout();
      valTp.paint(canvas,
          Offset(x + boxW / 2 - valTp.width / 2, startY + boxH / 2 - valTp.height / 2));

      if (vi < visible.length - 1) {
        final arrowX = x + boxW + 3;
        canvas.drawLine(
          Offset(arrowX, startY + boxH / 2),
          Offset(arrowX + spacing - 3, startY + boxH / 2),
          Paint()
            ..color = Colors.grey.withOpacity(0.4)
            ..strokeWidth = 1.5,
        );
      }
    }

    if (items.isEmpty) {
      final emptyTp = TextPainter(
        text: TextSpan(
            text: 'empty queue',
            style: TextStyle(
                color: Colors.grey.withOpacity(0.4),
                fontFamily: 'monospace',
                fontSize: 13)),
        textDirection: TextDirection.ltr,
      )..layout();
      emptyTp.paint(canvas,
          Offset((size.width - emptyTp.width) / 2, size.height / 2 - emptyTp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _QueuePainter old) => true;
}
