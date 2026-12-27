import 'dart:async';

import 'package:flutter/material.dart';

class TicTacToePage extends StatefulWidget {
  const TicTacToePage({super.key});

  @override
  State<TicTacToePage> createState() => _TicTacToePageState();
}

class _TicTacToePageState extends State<TicTacToePage> {
  static const List<List<int>> _lines = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  List<String> _board = List<String>.filled(9, '');
  String _current = 'X';
  String? _winner;
  bool _draw = false;
  bool _vsBot = true;
  Timer? _botTimer;

  int _xScore = 0;
  int _oScore = 0;
  int _drawScore = 0;

  bool get _finished => _winner != null || _draw;

  @override
  void dispose() {
    _botTimer?.cancel();
    super.dispose();
  }

  String? _winnerOn(List<String> board) {
    for (final line in _lines) {
      final first = board[line[0]];

      if (first.isNotEmpty &&
          first == board[line[1]] &&
          first == board[line[2]]) {
        return first;
      }
    }

    return null;
  }

  List<int>? get _winningLine {
    if (_winner == null) return null;

    for (final line in _lines) {
      if (_board[line[0]] == _winner &&
          _board[line[1]] == _winner &&
          _board[line[2]] == _winner) {
        return line;
      }
    }

    return null;
  }

  String get _status {
    if (_winner != null) {
      if (!_vsBot) return 'بازیکن $_winner برنده شد! 🎉';
      return _winner == 'X'
          ? 'آفرین! شما برنده شدید 🎉'
          : 'ربات برنده شد؛ دوباره تلاش کن!';
    }

    if (_draw) return 'بازی مساوی شد.';
    if (_vsBot && _current == 'O') {
      return 'ربات در حال فکر است...';
    }
    if (_vsBot) return 'نوبت شماست؛ نماد شما X است.';

    return 'نوبت بازیکن $_current است.';
  }

  void _changeMode(bool vsBot) {
    if (_vsBot == vsBot) return;

    _botTimer?.cancel();

    setState(() {
      _vsBot = vsBot;
      _board = List<String>.filled(9, '');
      _current = 'X';
      _winner = null;
      _draw = false;
      _xScore = 0;
      _oScore = 0;
      _drawScore = 0;
    });
  }

  void _newRound() {
    _botTimer?.cancel();

    setState(() {
      _board = List<String>.filled(9, '');
      _current = 'X';
      _winner = null;
      _draw = false;
    });
  }

  void _tapCell(int index) {
    if (_board[index].isNotEmpty ||
        _finished ||
        (_vsBot && _current == 'O')) {
      return;
    }

    setState(() {
      _board[index] = _current;
    });

    if (_finishTurn()) return;
    _scheduleBot();
  }

  bool _finishTurn() {
    final winner = _winnerOn(_board);

    if (winner != null) {
      _botTimer?.cancel();

      setState(() {
        _winner = winner;
        if (winner == 'X') {
          _xScore++;
        } else {
          _oScore++;
        }
      });

      return true;
    }

    if (!_board.contains('')) {
      setState(() {
        _draw = true;
        _drawScore++;
      });
      return true;
    }

    setState(() {
      _current = _current == 'X' ? 'O' : 'X';
    });

    return false;
  }

  void _scheduleBot() {
    if (!_vsBot || _current != 'O' || _finished) return;

    _botTimer?.cancel();
    _botTimer = Timer(const Duration(milliseconds: 550), () {
      if (!mounted || !_vsBot || _current != 'O' || _finished) {
        return;
      }

      final move = _chooseBotMove();
      if (move == -1) return;

      setState(() {
        _board[move] = 'O';
      });

      _finishTurn();
    });
  }

  int _chooseBotMove() {
    final winningMove = _tacticalMove('O');
    if (winningMove != null) return winningMove;

    final blockingMove = _tacticalMove('X');
    if (blockingMove != null) return blockingMove;

    if (_board[4].isEmpty) return 4;

    for (final index in [0, 2, 6, 8]) {
      if (_board[index].isEmpty) return index;
    }

    for (int index = 0; index < 9; index++) {
      if (_board[index].isEmpty) return index;
    }

    return -1;
  }

  int? _tacticalMove(String symbol) {
    for (int index = 0; index < 9; index++) {
      if (_board[index].isNotEmpty) continue;

      _board[index] = symbol;
      final wins = _winnerOn(_board) == symbol;
      _board[index] = '';

      if (wins) return index;
    }

    return null;
  }

  Widget _scoreBox(String title, int score, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$score',
              style: TextStyle(
                color: color,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final winningLine = _winningLine;

    return Scaffold(
      appBar: AppBar(
        title: const Text('دوز'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('بازی با ربات'),
                  selected: _vsBot,
                  onSelected: (_) => _changeMode(true),
                ),
                ChoiceChip(
                  label: const Text('دو نفره'),
                  selected: !_vsBot,
                  onSelected: (_) => _changeMode(false),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                _scoreBox(
                  _vsBot ? 'شما (X)' : 'بازیکن X',
                  _xScore,
                  const Color(0xFF6D4CC2),
                ),
                const SizedBox(width: 8),
                _scoreBox(
                  'مساوی',
                  _drawScore,
                  const Color(0xFF77717F),
                ),
                const SizedBox(width: 8),
                _scoreBox(
                  _vsBot ? 'ربات (O)' : 'بازیکن O',
                  _oScore,
                  const Color(0xFFFF8A4C),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              _status,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 18),
            Directionality(
              textDirection: TextDirection.ltr,
              child: AspectRatio(
                aspectRatio: 1,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 9,
                    mainAxisSpacing: 9,
                  ),
                  itemCount: 9,
                  itemBuilder: (context, index) {
                    final symbol = _board[index];
                    final highlighted =
                        winningLine?.contains(index) ?? false;

                    return Material(
                      color: highlighted
                          ? const Color(0xFFFFD866)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      elevation: 1,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _tapCell(index),
                        child: Center(
                          child: Text(
                            symbol,
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: symbol == 'X'
                                  ? const Color(0xFF6D4CC2)
                                  : const Color(0xFFFF8A4C),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _newRound,
              icon: const Icon(Icons.replay),
              label: const Text('دور جدید'),
            ),
            const SizedBox(height: 8),
            const Text(
              'در حالت دو نفره، گوشی را نوبتی به بازیکن بعدی بدهید.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF716B7C),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
