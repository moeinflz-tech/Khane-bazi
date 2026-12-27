import 'dart:math';

import 'package:flutter/material.dart';

class SnakeLadderPage extends StatefulWidget {
  const SnakeLadderPage({super.key});

  @override
  State<SnakeLadderPage> createState() => _SnakeLadderPageState();
}

class _SnakeLadderPageState extends State<SnakeLadderPage> {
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

  static const List<Color> _colors = [
    Color(0xFF7957D5),
    Color(0xFFFF8A4C),
    Color(0xFF24A98A),
    Color(0xFF3987D7),
  ];

  final Random _random = Random();

  int _playerCount = 2;
  bool _hasBot = true;
  List<int> _positions = [0, 0];
  int _currentPlayer = 0;
  int _dice = 1;
  int? _winner;
  bool _rolling = false;
  String _message = 'نوبت شماست؛ تاس بریز!';
  int _gameId = 0;

  bool get _currentIsBot => _hasBot && _currentPlayer == 1;

  String _playerName(int index) {
    if (index == 0) return 'شما';
    if (_hasBot && index == 1) return 'ربات';
    return 'بازیکن ${index + 1}';
  }

  void _startGame(int count, bool hasBot) {
    setState(() {
      _gameId++;
      _playerCount = count;
      _hasBot = hasBot;
      _positions = List<int>.filled(count, 0);
      _currentPlayer = 0;
      _dice = 1;
      _winner = null;
      _rolling = false;
      _message = 'نوبت شماست؛ تاس بریز!';
    });
  }

  Future<void> _showNewGameDialog() async {
    int selectedCount = _playerCount;
    bool selectedBot = _hasBot;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('بازی جدید'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('تعداد بازیکن‌ها'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final count in [2, 3, 4])
                        ChoiceChip(
                          label: Text('$count نفر'),
                          selected: selectedCount == count,
                          onSelected: (_) {
                            setDialogState(() {
                              selectedCount = count;
                            });
                          },
                        ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('بازی با ربات'),
                    subtitle: const Text('بازیکن دوم ربات می‌شود'),
                    value: selectedBot,
                    onChanged: (value) {
                      setDialogState(() {
                        selectedBot = value;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('انصراف'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    _startGame(selectedCount, selectedBot);
                  },
                  child: const Text('شروع'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  bool _gameIsValid(int gameId) {
    return mounted && gameId == _gameId;
  }

  Future<void> _scheduleBot() async {
    if (!mounted ||
        _rolling ||
        _winner != null ||
        !_currentIsBot) {
      return;
    }

    final gameId = _gameId;
    final player = _currentPlayer;

    await Future.delayed(const Duration(milliseconds: 750));

    if (!_gameIsValid(gameId) ||
        _rolling ||
        _winner != null ||
        _currentPlayer != player ||
        !_currentIsBot) {
      return;
    }

    await _rollDice();
  }

  Future<void> _rollDice() async {
    if (_rolling || _winner != null) return;

    final gameId = _gameId;
    final player = _currentPlayer;
    final roll = _random.nextInt(6) + 1;

    setState(() {
      _rolling = true;
      _dice = roll;
      _message = '${_playerName(player)} تاس $roll آورد.';
    });

    await Future.delayed(const Duration(milliseconds: 350));
    if (!_gameIsValid(gameId)) return;

    int destination = _positions[player] + roll;
    String result = '';

    if (destination > 100) {
      result = 'عدد از خانه‌های باقی‌مانده بیشتر بود؛ مهره حرکت نکرد.';
    } else {
      for (int step = 0; step < roll; step++) {
        await Future.delayed(const Duration(milliseconds: 100));
        if (!_gameIsValid(gameId)) return;

        setState(() {
          _positions[player]++;
        });
      }

      final jump = _ladders[destination] ?? _snakes[destination];

      if (jump != null) {
        await Future.delayed(const Duration(milliseconds: 300));
        if (!_gameIsValid(gameId)) return;

        final wasLadder = _ladders.containsKey(destination);

        setState(() {
          _positions[player] = jump;
        });

        result = wasLadder
            ? 'نردبان: $destination ← $jump.'
            : 'مار: $destination ← $jump.';
        destination = jump;
      }

      if (destination == 100) {
        setState(() {
          _winner = player;
          _rolling = false;
          _message = '${_playerName(player)} برنده شد! 🎉';
        });
        return;
      }
    }

    if (!_gameIsValid(gameId)) return;

    setState(() {
      if (roll == 6) {
        const extraTurn = 'تاس ۶ بود؛ همین بازیکن دوباره تاس می‌ریزد.';
        _message = result.isEmpty ? extraTurn : '$result $extraTurn';
      } else {
        _currentPlayer = (player + 1) % _playerCount;
        final turn = 'نوبت ${_playerName(_currentPlayer)} است.';
        _message = result.isEmpty ? turn : '$result $turn';
      }

      _rolling = false;
    });

    _scheduleBot();
  }

  int _cellNumber(int index) {
    final displayRow = index ~/ 10;
    final column = index % 10;
    final boardRow = 9 - displayRow;

    if (boardRow.isEven) {
      return boardRow * 10 + column + 1;
    }

    return boardRow * 10 + (9 - column) + 1;
  }

  Widget _buildPlayers() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [
        for (int i = 0; i < _playerCount; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: i == _currentPlayer
                  ? _colors[i].withOpacity(0.14)
                  : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: i == _currentPlayer
                    ? _colors[i]
                    : const Color(0xFFE3DDEA),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 6,
                  backgroundColor: _colors[i],
                ),
                const SizedBox(width: 5),
                Text(
                  '${_playerName(i)}: ${_positions[i]}',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildBoard() {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFF8A70C4),
              width: 2,
            ),
          ),
          child: GridView.builder(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 10,
            ),
            itemCount: 100,
            itemBuilder: (context, index) {
              return _buildCell(_cellNumber(index), index);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCell(int number, int index) {
    final row = index ~/ 10;
    final column = index % 10;
    final isLadder = _ladders.containsKey(number);
    final jump = isLadder ? _ladders[number] : _snakes[number];

    final tokens = [
      for (int i = 0; i < _playerCount; i++)
        if (_positions[i] == number) i,
    ];

    Color background = (row + column).isEven
        ? const Color(0xFFFFF8E8)
        : const Color(0xFFEDE8FA);

    if (number == 100) {
      background = const Color(0xFFFFD866);
    }

    return Container(
      decoration: BoxDecoration(
        color: background,
        border: Border.all(
          color: Colors.white,
          width: 0.6,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 1,
            left: 2,
            child: Text(
              '$number',
              style: TextStyle(
                fontSize: 7,
                color: Colors.black54,
                fontWeight:
                    number == 100 ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          if (jump != null)
            Positioned(
              bottom: 0,
              right: 1,
              child: Text(
                (isLadder ? '↑' : '↓') + jump.toString(),
                style: TextStyle(
                  fontSize: 6,
                  fontWeight: FontWeight.bold,
                  color: isLadder
                      ? Colors.green.shade700
                      : Colors.red.shade700,
                ),
              ),
            ),
          if (tokens.isNotEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Wrap(
                  spacing: 1,
                  runSpacing: 1,
                  children: [
                    for (final player in tokens)
                      Container(
                        width: tokens.length == 1 ? 15 : 9,
                        height: tokens.length == 1 ? 15 : 9,
                        decoration: BoxDecoration(
                          color: _colors[player],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 1,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 2,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    final canRoll =
        !_rolling && _winner == null && !_currentIsBot;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              color: const Color(0xFFEDE8FA),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'تاس',
                  style: TextStyle(fontSize: 11),
                ),
                Text(
                  '$_dice',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6D4CC2),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: canRoll ? () => _rollDice() : null,
                icon: const Icon(Icons.casino),
                label: Text(
                  _rolling
                      ? 'صبر کن...'
                      : _currentIsBot
                          ? 'نوبت ربات'
                          : 'تاس بریز',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مار و پله'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'بازی جدید',
            onPressed: _rolling ? null : _showNewGameDialog,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            _buildPlayers(),
            const SizedBox(height: 12),
            Text(
              _message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildBoard(),
            const SizedBox(height: 8),
            const Text(
              '↑ نردبان   •   ↓ مار   •   برای برد دقیقاً به ۱۰۰ برس',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFF716B7C),
              ),
            ),
            const SizedBox(height: 12),
            _buildControls(),
                        if (_winner != null) ...[
              const SizedBox(height: 10),
              FilledButton.tonalIcon(
                onPressed: () {
                  _startGame(_playerCount, _hasBot);
                },
                icon: const Icon(Icons.replay),
                                label: const Text('شروع دوباره'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
