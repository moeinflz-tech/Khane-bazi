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
    return Semantics(
      label: 'صفحه رنگی بازی مار و پله',
      child: AspectRatio(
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

  static const Map<int, int> _ladders = {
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

  static const Map<int, int> _snakes = {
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

  static const List<Color> _cellColors = [
    Color(0xFFFFD84D),
    Color(0xFF66D4ED),
    Color(0xFFF48FBF),
    Color(0xFFB4DC4B),
  ];

  static const List<Color> _snakeColors = [
    Color(0xFF68C94F),
    Color(0xFFF06FA8),
    Color(0xFFFFCB3D),
    Color(0xFF42C7B5),
  ];

  late Rect _grid;
  late double _cell;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final frame = Rect.fromLTWH(
      2,
      2,
      size.width - 4,
      size.height - 4,
    );

    final frameRRect = RRect.fromRectAndRadius(
      frame,
      const Radius.circular(22),
    );

    final framePath = Path()..addRRect(frameRRect);
    canvas.drawShadow(
      framePath,
      Colors.black38,
      7,
      false,
    );

    final framePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          Color(0xFF1765B5),
          Color(0xFF073783),
        ],
      ).createShader(frame);

    canvas.drawRRect(frameRRect, framePaint);

    canvas.drawRRect(
      frameRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xFF71C9F2),
    );

    _grid = frame.deflate(size.width * 0.027);
    _cell = _grid.width / 10;

    _drawCells(canvas);
    _drawFinishStar(canvas);

    for (final ladder in _ladders.entries) {
      _drawLadder(canvas, ladder.key, ladder.value);
    }

    int snakeIndex = 0;

    for (final snake in _snakes.entries) {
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

  Offset _cellCenter(int number) {
    final index = number - 1;
    final rowFromBottom = index ~/ 10;
    final offset = index % 10;

    final column = rowFromBottom.isEven
        ? offset
        : 9 - offset;

    return Offset(
      _grid.left + (column + 0.5) * _cell,
      _grid.bottom - (rowFromBottom + 0.5) * _cell,
    );
  }

  Rect _cellRect(int number) {
    return Rect.fromCenter(
      center: _cellCenter(number),
      width: _cell,
      height: _cell,
    );
  }

  void _drawCells(Canvas canvas) {
    for (int number = 1; number <= 100; number++) {
      final row = (number - 1) ~/ 10;
      final rect = _cellRect(number).deflate(_cell * 0.045);

      Color color = _cellColors[(number + row * 2) % 4];

      if (number == 100) {
        color = const Color(0xFFFFC928);
      }

      final cell = RRect.fromRectAndRadius(
        rect,
        Radius.circular(_cell * 0.16),
      );

      canvas.drawRRect(
        cell.shift(Offset(0, _cell * 0.035)),
        Paint()..color = Colors.black26,
      );

      canvas.drawRRect(
        cell,
        Paint()..color = color,
      );

      canvas.drawRRect(
        cell,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(0.7, _cell * 0.025)
          ..color = Colors.white60,
      );
    }
  }

  void _drawFinishStar(Canvas canvas) {
    _drawStar(
      canvas,
      _cellCenter(100) + Offset(_cell * 0.08, _cell * 0.12),
      _cell * 0.29,
      const Color(0xFFFFF3A1),
    );
  }

  void _drawStar(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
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
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawLadder(Canvas canvas, int from, int to) {
    final start = _cellCenter(from);
    final end = _cellCenter(to);
    final vector = end - start;
    final distance = vector.distance;

    if (distance == 0) return;

    final direction = vector / distance;
    final normal = Offset(-direction.dy, direction.dx);
    final halfWidth = _cell * 0.17;

    final shadow = Paint()
      ..color = Colors.black38
      ..strokeWidth = _cell * 0.12
      ..strokeCap = StrokeCap.round;

    final darkWood = Paint()
      ..color = const Color(0xFF75401F)
      ..strokeWidth = _cell * 0.11
      ..strokeCap = StrokeCap.round;

    final lightWood = Paint()
      ..color = const Color(0xFFE1A04B)
      ..strokeWidth = _cell * 0.065
      ..strokeCap = StrokeCap.round;

    for (final side in [-1.0, 1.0]) {
      final offset = normal * (halfWidth * side);
      final a = start + offset;
      final b = end + offset;

      canvas.drawLine(
        a + Offset(1, 2),
        b + Offset(1, 2),
        shadow,
      );
      canvas.drawLine(a, b, darkWood);
      canvas.drawLine(a, b, lightWood);
    }

    final rungCount = math.max(
      3,
      (distance / (_cell * 0.62)).floor(),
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
    final start = _cellCenter(from);
    final end = _cellCenter(to);
    final vector = end - start;
    final distance = vector.distance;

    if (distance == 0) return;

    final normal = Offset(
      -vector.dy / distance,
      vector.dx / distance,
    );

    final bend = math.min(
          distance * 0.24,
          _cell * 1.35,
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

    final color = _snakeColors[index % _snakeColors.length];
    final darkColor = Color.lerp(
      color,
      Colors.black,
      0.42,
    )!;

    canvas.drawPath(
      path.shift(Offset(1, _cell * 0.05)),
      Paint()
        ..color = Colors.black38
        ..style = PaintingStyle.stroke
        ..strokeWidth = _cell * 0.34
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = darkColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = _cell * 0.34
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = _cell * 0.26
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white38
        ..style = PaintingStyle.stroke
        ..strokeWidth = _cell * 0.045
        ..strokeCap = StrokeCap.round,
    );

    for (final metric in path.computeMetrics()) {
      for (final fraction in [0.25, 0.45, 0.65, 0.82]) {
        final tangent = metric.getTangentForOffset(
          metric.length * fraction,
        );

        if (tangent == null) continue;

        canvas.drawCircle(
          tangent.position,
          _cell * 0.065,
          Paint()..color = darkColor.withOpacity(0.65),
        );
      }
    }

    canvas.drawCircle(
      start,
      _cell * 0.24,
      Paint()..color = darkColor,
    );

    canvas.drawCircle(
      start,
      _cell * 0.20,
      Paint()..color = color,
    );

    final eyeY = start.dy - _cell * 0.055;

    for (final side in [-1.0, 1.0]) {
      final eye = Offset(
        start.dx + side * _cell * 0.078,
        eyeY,
      );

      canvas.drawCircle(
        eye,
        _cell * 0.070,
        Paint()..color = Colors.white,
      );

      canvas.drawCircle(
        eye + Offset(0, _cell * 0.012),
        _cell * 0.031,
        Paint()..color = const Color(0xFF18313A),
      );
    }
  }

  String _persianNumber(int value) {
    const english = [
      '0',
      '1',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
    ];

    const persian = [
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

    String result = value.toString();

    for (int i = 0; i < 10; i++) {
      result = 
