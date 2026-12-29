import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class SnakeLadderArtBoard extends StatelessWidget {
  const SnakeLadderArtBoard({
    super.key,
    required this.positions,
    required this.playerColors,
  });

  final List<int> positions;
  final List<Color> playerColors;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33062B62),
              blurRadius: 16,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _BoardPainter(
                positions: positions,
                playerColors: playerColors,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

class _BoardPainter extends CustomPainter {
  _BoardPainter({
    required this.positions,
    required this.playerColors,
  });

  final List<int> positions;
  final List<Color> playerColors;

  static const Map<int, int> ladders = {
    1: 38,
    4: 14,
    9: 31,
    21: 42,
    28: 84,
    36: 44,
    51: 67,
    71: 91,
    80: 100,
  };

  static const Map<int, int> snakes = {
    16: 6,
    47: 26,
    49: 11,
    56: 53,
    62: 19,
    64: 60,
    87: 24,
    93: 73,
    95: 75,
    98: 78,
  };

  static const List<Color> cellColors = [
    Color(0xFFFFD84D),
    Color(0xFF66D4ED),
    Color(0xFFF48FBF),
    Color(0xFFB4DC4B),
  ];

  static const List<Color> snakeColors = [
    Color(0xFF68C94F),
    Color(0xFFF06FA8),
    Color(0xFFFFCB3D),
    Color(0xFF42C7B5),
  ];

  late Rect grid;
  late double cell;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final frame = Rect.fromLTWH(
      2,
      2,
      size.width - 4,
      size.height - 4,
    );

    final roundedFrame = RRect.fromRectAndRadius(
      frame,
      const Radius.circular(22),
    );

    canvas.drawShadow(
      Path()..addRRect(roundedFrame),
      Colors.black38,
      7,
      false,
    );

    canvas.drawRRect(
      roundedFrame,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFF1765B5),
            Color(0xFF073783),
          ],
        ).createShader(frame),
    );

    canvas.drawRRect(
      roundedFrame,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xFF71C9F2),
    );

    final padding = size.width * 0.028;

    grid = Rect.fromLTWH(
      frame.left + padding,
      frame.top + padding,
      frame.width - padding * 2,
      frame.height - padding * 2,
    );

    cell = grid.width / 10;

    _drawCells(canvas);
    _drawStar(
      canvas,
      _center(100) + Offset(cell * 0.08, cell * 0.12),
      cell * 0.28,
    );

    for (final ladder in ladders.entries) {
      _drawLadder(canvas, ladder.key, ladder.value);
    }

    int snakeIndex = 0;

    for (final snake in snakes.entries) {
      _drawSnake(
        canvas,
        snake.key,
        snake.value,
        snakeIndex,
      );
      snakeIndex++;
    }

    _drawNumbers(canvas);
    _drawTokens(canvas);
  }

  Offset _center(int number) {
    final index = number - 1;
    final rowFromBottom = index ~/ 10;
    final offset = index % 10;

    final column = rowFromBottom.isEven
        ? offset
        : 9 - offset;

    return Offset(
      grid.left + (column + 0.5) * cell,
      grid.bottom - (rowFromBottom + 0.5) * cell,
    );
  }

  Rect _rect(int number) {
    return Rect.fromCenter(
      center: _center(number),
      width: cell,
      height: cell,
    );
  }

  void _drawCells(Canvas canvas) {
    for (int number = 1; number <= 100; number++) {
      final row = (number - 1) ~/ 10;
      final rect = _rect(number).deflate(cell * 0.045);

      var color = cellColors[(number + row * 2) % 4];

      if (number == 100) {
        color = const Color(0xFFFFC928);
      }

      final roundedCell = RRect.fromRectAndRadius(
        rect,
        Radius.circular(cell * 0.16),
      );

      canvas.drawRRect(
        roundedCell.shift(Offset(0, cell * 0.035)),
        Paint()..color = Colors.black26,
      );

      canvas.drawRRect(
        roundedCell,
        Paint()..color = color,
      );

      canvas.drawRRect(
        roundedCell,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(0.7, cell * 0.025)
          ..color = Colors.white60,
      );
    }
  }

  void _drawStar(
    Canvas canvas,
    Offset center,
    double radius,
  ) {
    final path = Path();

    for (int i = 0; i < 10; i++) {
      final angle = -math.pi / 2 + i * math.pi / 5;
      final currentRadius = i.isEven ? radius : radius * 0.45;

      final point = Offset(
        center.dx + math.cos(angle) * currentRadius,
        center.dy + math.sin(angle) * currentRadius,
      );

      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }

    path.close();

    canvas.drawPath(
      path,
      Paint()..color = const Color(0xFFFFF3A1),
    );
  }

  void _drawLadder(Canvas canvas, int from, int to) {
    final start = _center(from);
    final end = _center(to);
    final vector = end - start;
    final distance = vector.distance;

    if (distance == 0) return;

    final direction = vector / distance;
    final normal = Offset(-direction.dy, direction.dx);
    final halfWidth = cell * 0.17;

    final darkWood = Paint()
      ..color = const Color(0xFF75401F)
      ..strokeWidth = cell * 0.11
      ..strokeCap = StrokeCap.round;

    final lightWood = Paint()
      ..color = const Color(0xFFE1A04B)
      ..strokeWidth = cell * 0.065
      ..strokeCap = StrokeCap.round;

    for (final side in [-1.0, 1.0]) {
      final offset = normal * (halfWidth * side);
      final a = start + offset;
      final b = end + offset;

      canvas.drawLine(
        a + const Offset(1, 2),
        b + const Offset(1, 2),
        Paint()
          ..color = Colors.black38
          ..strokeWidth = cell * 0.12
          ..strokeCap = StrokeCap.round,
      );

      canvas.drawLine(a, b, darkWood);
      canvas.drawLine(a, b, lightWood);
    }

    final rungCount = math.max(
      3,
      (distance / (cell * 0.62)).floor(),
    );

    for (int i = 0; i <= rungCount; i++) {
      final center = Offset.lerp(
        start,
        end,
        i / rungCount,
      )!;

      final a = center + normal * (halfWidth * 0.92);
      final b = center - normal * (halfWidth * 0.92);

      canvas.drawLine(a, b, darkWood);
      canvas.drawLine(a, b, lightWood);
    }
  }

  void _drawSnake(
    Canvas canvas,
    int from,
    int to,
    int index,
  ) {
    final start = _center(from);
    final end = _center(to);
    final vector = end - start;
    final distance = vector.distance;

    if (distance == 0) return;

    final normal = Offset(
      -vector.dy / distance,
      vector.dx / distance,
    );

    final bend = math.min(
          distance * 0.24,
          cell * 1.35,
        ) *
        (index.isEven ? 1.0 : -1.0);

    final control1 = Offset.lerp(start, end, 0.30)! +
        normal * bend;

    final control2 = Offset.lerp(start, end, 0.68)! -
        normal * (bend * 0.65);

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(
        control1.dx,
        control1.dy,
        control2.dx,
        control2.dy,
        end.dx,
        end.dy,
      );

    final color = snakeColors[index % snakeColors.length];

    final darkColor = Color.lerp(
      color,
      Colors.black,
      0.42,
    )!;

    canvas.drawPath(
      path.shift(Offset(1, cell * 0.05)),
      Paint()
        ..color = Colors.black38
        ..style = PaintingStyle.stroke
        ..strokeWidth = cell * 0.34
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = darkColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = cell * 0.34
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = cell * 0.26
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white38
        ..style = PaintingStyle.stroke
        ..strokeWidth = cell * 0.045
        ..strokeCap = StrokeCap.round,
    );

    for (final metric in path.computeMetrics()) {
      for (final fraction in [0.25, 0.45, 0.65, 0.82]) {
        final tangent = metric.getTangentForOffset(
          metric.length * fraction,
        );

        if (tangent != null) {
          canvas.drawCircle(
            tangent.position,
            cell * 0.065,
            Paint()..color = darkColor.withOpacity(0.65),
          );
        }
      }
    }

    canvas.drawCircle(
      start,
      cell * 0.24,
      Paint()..color = darkColor,
    );

    canvas.drawCircle(
      start,
      cell * 0.20,
      Paint()..color = color,
    );

    for (final side in [-1.0, 1.0]) {
      final eye = Offset(
        start.dx + side * cell * 0.078,
        start.dy - cell * 0.055,
      );

      canvas.drawCircle(
        eye,
        cell * 0.070,
        Paint()..color = Colors.white,
      );

      canvas.drawCircle(
        eye + Offset(0, cell * 0.012),
        cell * 0.031,
        Paint()..color = const Color(0xFF18313A),
      );
    }
  }

  String _persianNumber(int value) {
    const digits = [
      '۰',
      '۱',
      '۲',
      '۳',
      '۴',
      '۵',
      '۶',
      '۷',
      '۸',
      '۹',
    ];

    return value
        .toString()
        .split('')
        .map((digit) => digits[int.parse(digit)])
        .join();
  }

  void _drawNumbers(Canvas canvas) {
    for (int number = 1; number <= 100; number++) {
      final rect = _rect(number);

      final text = TextPainter(
        text: TextSpan(
          text: _persianNumber(number),
          style: TextStyle(
            color: const Color(0xFF173B65),
            fontSize: cell * 0.25,
            fontWeight: FontWeight.w800,
            height: 1,
            shadows: const [
              Shadow(
                color: Colors.white70,
                blurRadius: 2,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: cell * 0.75);

      text.paint(
        canvas,
        rect.topLeft +
            Offset(
              cell * 0.11,
              cell * 0.09,
            ),
      );
    }
  }

  void _drawTokens(Canvas canvas) {
    final count = math.min(
      positions.length,
      playerColors.length,
    );

    for (int player = 0; player < count; player++) {
      final position = positions[player];

      if (position < 0 || position > 100) continue;

      final group = <int>[
        for (int i = 0; i < positions.length; i++)
          if (positions[i] == position) i,
      ];

      final groupIndex = group.indexOf(player);
      final single = group.length == 1;
      final radius = cell * (single ? 0.19 : 0.125);

      Offset center;

      if (position == 0) {
        center = _center(1) +
            Offset(
              -cell * 0.20,
              cell * 0.22,
            );
      } else {
        center = _center(position);
      }

      if (!single) {
        const offsets = [
          Offset(-0.16, -0.15),
          Offset(0.16, 0.15),
          Offset(0.16, -0.15),
          Offset(-0.16, 0.15),
        ];

        final offset = offsets[groupIndex % 4];

        center += Offset(
          offset.dx * cell,
          offset.dy * cell,
        );
      }

      canvas.drawCircle(
        center + Offset(0, radius * 0.30),
        radius * 1.08,
        Paint()..color = Colors.black38,
      );

      canvas.drawCircle(
        center,
        radius + 1.4,
        Paint()..color = Colors.white,
      );

      canvas.drawCircle(
        center,
        radius,
        Paint()..color = playerColors[player],
      );

      canvas.drawCircle(
        center +
            Offset(
              -radius * 0.28,
              -radius * 0.32,
            ),
        radius * 0.25,
        Paint()..color = Colors.white70,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BoardPainter oldDelegate) {
    return !listEquals(
          oldDelegate.positions,
          positions,
        ) ||
        !listEquals(
          oldDelegate.playerColors,
          playerColors,
        );
  }
}
