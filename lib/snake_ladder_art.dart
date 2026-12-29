import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class SnakeLadderArtBoard extends StatelessWidget {
  final List<int> positions;
  final List<Color> playerColors;

  const SnakeLadderArtBoard({
    super.key,
    required this.positions,
    required this.playerColors,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: CustomPaint(
          painter: _BoardPainter(
            positions: positions,
            playerColors: playerColors,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _BoardPainter extends CustomPainter {
  final List<int> positions;
  final List<Color> playerColors;

  late Rect _boardRect;
  late double _cell;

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

  _BoardPainter({
    required this.positions,
    required this.playerColors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final outerRect = Offset.zero & size;
    final outerRadius = Radius.circular(
      size.shortestSide * 0.04,
    );
    final outerRRect = RRect.fromRectAndRadius(
      outerRect,
      outerRadius,
    );

    final framePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: const [
          Color(0xFF43B7E8),
          Color(0xFF237FB8),
          Color(0xFF155386),
        ],
      ).createShader(outerRect);

    canvas.drawRRect(outerRRect, framePaint);

    canvas.drawRRect(
      outerRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.shortestSide * 0.012
        ..color = const Color(0xFF124A78),
    );

    final boardSide = math.min(size.width, size.height) * 0.90;

    _boardRect = Rect.fromLTWH(
      (size.width - boardSide) / 2,
      (size.height - boardSide) / 2,
      boardSide,
      boardSide,
    );
    _cell = boardSide / 10;

    final boardRRect = RRect.fromRectAndRadius(
      _boardRect,
      Radius.circular(_cell * 0.24),
    );

    canvas.save();
    canvas.clipRRect(boardRRect);

    canvas.drawRect(
      _boardRect,
      Paint()..color = const Color(0xFFFFF9E9),
    );

    _drawCells(canvas);
    _drawFinishStar(canvas);
    _drawLadders(canvas);
    _drawSnakes(canvas);
    _drawNumbers(canvas);

    canvas.restore();

    canvas.drawRRect(
      boardRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _cell * 0.075
        ..color = const Color(0xFFBEEFFF),
    );

    _drawTokens(canvas);
  }

  void _drawCells(Canvas canvas) {
    const palette = <Color>[
      Color(0xFFFFF3A6),
      Color(0xFFFFC9B8),
      Color(0xFFC8EEFB),
      Color(0xFFD8F2BB),
      Color(0xFFE3D2FA),
      Color(0xFFFFDFEA),
    ];

    for (int row = 0; row < 10; row++) {
      for (int column = 0; column < 10; column++) {
        final rawRect = Rect.fromLTWH(
          _boardRect.left + column * _cell,
          _boardRect.top + row * _cell,
          _cell,
          _cell,
        );

        final cellRect = rawRect.deflate(_cell * 0.035);
        final cellRRect = RRect.fromRectAndRadius(
          cellRect,
          Radius.circular(_cell * 0.11),
        );

        canvas.drawRRect(
          cellRRect,
          Paint()
            ..color = palette[(row * 3 + column) % palette.length],
        );

        canvas.drawRRect(
          cellRRect,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = _cell * 0.018
            ..color = const Color(0x88FFFFFF),
        );

        canvas.drawLine(
          Offset(
            cellRect.left + _cell * 0.10,
            cellRect.top + _cell * 0.08,
          ),
          Offset(
            cellRect.right - _cell * 0.10,
            cellRect.top + _cell * 0.08,
          ),
          Paint()
            ..strokeWidth = _cell * 0.025
            ..strokeCap = StrokeCap.round
            ..color = const Color(0x66FFFFFF),
        );
      }
    }
  }

  int _squareAt(int row, int column) {
    final rowFromBottom = 9 - row;

    if (rowFromBottom.isEven) {
      return rowFromBottom * 10 + column + 1;
    }

    return rowFromBottom * 10 + (9 - column) + 1;
  }

  Offset _pointForSquare(int square) {
    if (square <= 0) {
      return Offset(
        _boardRect.left + _cell * 0.50,
        _boardRect.bottom + _cell * 0.05,
      );
    }

    final value = square > 100 ? 100 : square;
    final index = value - 1;
    final rowFromBottom = index ~/ 10;
    final indexInRow = index % 10;

    final column = rowFromBottom.isEven
        ? indexInRow
        : 9 - indexInRow;
    final visualRow = 9 - rowFromBottom;

    return Offset(
      _boardRect.left + (column + 0.5) * _cell,
      _boardRect.top + (visualRow + 0.5) * _cell,
    );
  }

  void _drawFinishStar(Canvas canvas) {
    final center = _pointForSquare(100).translate(
      0,
      _cell * 0.08,
    );

    final star = _starPath(
      center,
      _cell * 0.28,
      _cell * 0.13,
    );

    canvas.drawPath(
      star,
      Paint()..color = const Color(0xFFFFC928),
    );

    canvas.drawPath(
      star,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _cell * 0.035
        ..color = const Color(0xFFE58B22),
    );
  }

  Path _starPath(
    Offset center,
    double outerRadius,
    double innerRadius,
  ) {
    final path = Path();

    for (int i = 0; i < 10; i++) {
      final radius = i.isEven ? outerRadius : innerRadius;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final point = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );

      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }

    path.close();
    return path;
  }

  void _drawLadders(Canvas canvas) {
    for (final entry in _ladders.entries) {
      final start = _pointForSquare(entry.key);
      final end = _pointForSquare(entry.value);
      final delta = end - start;
      final distance = delta.distance;

      if (distance < 0.001) continue;

      final direction = delta / distance;
      final normal = Offset(-direction.dy, direction.dx);
      final railDistance = _cell * 0.13;

      final rungCount = math.max(
        3,
        math.min(
          12,
          (distance / (_cell * 0.48)).floor(),
        ),
      );

      for (int i = 1; i <= rungCount; i++) {
        final t = i / (rungCount + 1);
        final center = Offset.lerp(start, end, t)!;

        _drawWoodLine(
          canvas,
          center - normal * railDistance,
          center + normal * railDistance,
          _cell * 0.085,
        );
      }

      _drawWoodLine(
        canvas,
        start - normal * railDistance,
        end - normal * railDistance,
        _cell * 0.11,
      );

      _drawWoodLine(
        canvas,
        start + normal * railDistance,
        end + normal * railDistance,
        _cell * 0.11,
      );
    }
  }

  void _drawWoodLine(
    Canvas canvas,
    Offset start,
    Offset end,
    double width,
  ) {
    canvas.drawLine(
      start,
      end,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width
        ..color = const Color(0xFF795034),
    );

    canvas.drawLine(
      start,
      end,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width * 0.55
        ..color = const Color(0xFFE0AA62),
    );
  }

  void _drawSnakes(Canvas canvas) {
    const bodyColors = <Color>[
      Color(0xFF43A65B),
      Color(0xFF24A69A),
      Color(0xFF8A64C5),
      Color(0xFFE16A55),
      Color(0xFF5A9E45),
    ];

    final entries = _snakes.entries.toList(growable: false);

    for (int i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final head = _pointForSquare(entry.key);
      final tail = _pointForSquare(entry.value);
      final delta = tail - head;
      final distance = delta.distance;

      if (distance < 0.001) continue;

      final normal = Offset(
        -delta.dy / distance,
        delta.dx / distance,
      );

      final bendDirection = i.isEven ? 1.0 : -1.0;
      final bend = math.min(
            _cell * 0.75,
            math.max(_cell * 0.28, distance * 0.16),
          ) *
          bendDirection;

      final control1 =
          head + delta * 0.30 + normal * bend;
      final control2 =
          head + delta * 0.70 - normal * bend;

      final path = Path()
        ..moveTo(head.dx, head.dy)
        ..cubicTo(
          control1.dx,
          control1.dy,
          control2.dx,
          control2.dy,
          tail.dx,
          tail.dy,
        );

      final bodyColor = bodyColors[i % bodyColors.length];

      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = _cell * 0.31
          ..color = const Color(0xFF285C49),
      );

      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = _cell * 0.23
          ..color = bodyColor,
      );

      canvas.drawCircle(
        tail,
        _cell * 0.075,
        Paint()..color = bodyColor,
      );

      for (final t in const <double>[
        0.20,
        0.38,
        0.56,
        0.74,
        0.88,
      ]) {
        final spot = _cubicPoint(
          head,
          control1,
          control2,
          tail,
          t,
        );

        canvas.drawCircle(
          spot,
          _cell * 0.038,
          Paint()..color = const Color(0xCCFFF2A6),
        );
      }

      final headRect = Rect.fromCenter(
        center: head,
        width: _cell * 0.40,
        height: _cell * 0.34,
      );

      canvas.drawOval(
        headRect,
        Paint()..color = const Color(0xFF285C49),
      );

      canvas.drawOval(
        headRect.deflate(_cell * 0.035),
        Paint()..color = bodyColor,
      );

      for (final eyeX in const <double>[-0.065, 0.065]) {
        final eyeCenter = head +
            Offset(
              _cell * eyeX,
              -_cell * 0.055,
            );

        canvas.drawCircle(
          eyeCenter,
          _cell * 0.052,
          Paint()..color = Colors.white,
        );

        canvas.drawCircle(
          eyeCenter + Offset(0, _cell * 0.008),
          _cell * 0.025,
          Paint()..color = const Color(0xFF17322D),
        );
      }
    }
  }

  Offset _cubicPoint(
    Offset point0,
    Offset point1,
    Offset point2,
    Offset point3,
    double t,
  ) {
    final u = 1 - t;

    return point0 * (u * u * u) +
        point1 * (3 * u * u * t) +
        point2 * (3 * u * t * t) +
        point3 * (t * t * t);
  }

  void _drawNumbers(Canvas canvas) {
    for (int row = 0; row < 10; row++) {
      for (int column = 0; column < 10; column++) {
        final square = _squareAt(row, column);

        final textPainter = TextPainter(
          text: TextSpan(
            text: _persianNumber(square),
            style: TextStyle(
              color: const Color(0xFF244D66),
              fontSize: square == 100
                  ? _cell * 0.16
                  : _cell * 0.19,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
        );

        textPainter.layout(maxWidth: _cell * 0.84);

        textPainter.paint(
          canvas,
          Offset(
            _boardRect.left +
                column * _cell +
                _cell * 0.09,
            _boardRect.top +
                row * _cell +
                _cell * 0.09,
          ),
        );
      }
    }
  }

  String _persianNumber(int value) {
    const persianDigits = <String>[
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
      result = result.replaceAll(
        i.toString(),
        persianDigits[i],
      );
    }

    return result;
  }

  void _drawTokens(Canvas canvas) {
    final groups = <int, List<int>>{};

    for (int i = 0; i < positions.length; i++) {
      int square = positions[i];

      if (square < 0) square = 0;
      if (square > 100) square = 100;

      groups.putIfAbsent(square, () => <int>[]).add(i);
    }

    for (final entry in groups.entries) {
      final group = entry.value;
      final center = _pointForSquare(entry.key);
      final offsets = _tokenOffsets(group.length);

      // Larger than before: clear on a phone screen.
      final radius = _cell *
          (group.length == 1 ? 0.25 : 0.23);

      for (int i = 0; i < group.length; i++) {
        final tokenCenter = center +
            Offset(
              offsets[i].dx * _cell,
              offsets[i].dy * _cell,
            );

        _drawSingleToken(
          canvas,
          tokenCenter,
          radius,
          _colorForPlayer(group[i]),
        );
      }
    }
  }

  List<Offset> _tokenOffsets(int count) {
    if (count <= 1) {
      return const <Offset>[Offset.zero];
    }

    if (count == 2) {
      return const <Offset>[
        Offset(-0.20, 0.13),
        Offset(0.20, -0.13),
      ];
    }

    if (count == 3) {
      return const <Offset>[
        Offset(-0.21, 0.15),
        Offset(0.21, 0.15),
        Offset(0, -0.21),
      ];
    }

    if (count == 4) {
      return const <Offset>[
        Offset(-0.20, -0.20),
        Offset(0.20, -0.20),
        Offset(-0.20, 0.20),
        Offset(0.20, 0.20),
      ];
    }

    return List<Offset>.generate(count, (index) {
      final angle =
          -math.pi / 2 + 2 * math.pi * index / count;

      return Offset(
        math.cos(angle) * 0.21,
        math.sin(angle) * 0.21,
      );
    });
  }

  void _drawSingleToken(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
  ) {
    canvas.drawCircle(
      center + Offset(0, radius * 0.18),
      radius * 1.06,
      Paint()..color = const Color(0x44000000),
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()..color = Colors.white,
    );

    final tokenRect = Rect.fromCircle(
      center: center,
      radius: radius,
    );

    final tokenPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.45),
        radius: 1,
        colors: <Color>[
          Color.lerp(color, Colors.white, 0.72)!,
          color,
          Color.lerp(color, Colors.black, 0.25)!,
        ],
        stops: const <double>[0.0, 0.32, 1.0],
      ).createShader(tokenRect);

    canvas.drawCircle(
      center,
      radius * 0.88,
      tokenPaint,
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: center +
            Offset(
              -radius * 0.24,
              -radius * 0.29,
            ),
        width: radius * 0.60,
        height: radius * 0.30,
      ),
      Paint()..color = const Color(0xB3FFFFFF),
    );
  }

  Color _colorForPlayer(int index) {
    const fallbackColors = <Color>[
      Color(0xFFE53935),
      Color(0xFF1E88E5),
      Color(0xFF24A98A),
      Color(0xFFF0A33B),
    ];

    // Keep the first two pieces red and blue.
    if (index == 0) return fallbackColors[0];
    if (index == 1) return fallbackColors[1];

    if (index < playerColors.length) {
      return playerColors[index];
    }

    return fallbackColors[index % fallbackColors.length];
  }

  @override
  bool shouldRepaint(
    covariant _BoardPainter oldDelegate,
  ) {
    return !listEquals(
          positions,
          oldDelegate.positions,
        ) ||
        !listEquals(
          playerColors,
          oldDelegate.playerColors,
        );
  }
}
