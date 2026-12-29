import 'dart:math';

import 'package:flutter/material.dart';

import 'snake_ladder_art.dart';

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
      result = result.replaceAll(english[i], persian[i]);
    }

    return result;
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
                          label: Text(
                            '${_persianNumber(count)} نفر',
                          ),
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
                    subtitle: const Text(
                      'بازیکن دوم ربات می‌شود',
                    ),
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
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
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

    await Future.delayed(
      const Duration(milliseconds: 750),
    );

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
      _message =
          '${_playerName(player)} تاس ${_persianNumber(roll)} آورد.';
    });

    await Future.delayed(
      const Duration(milliseconds: 350),
    );

    if (!_gameIsValid(gameId)) return;

    int destination = _positions[player] + roll;
    String result = '';

    if (destination > 100) {
      result =
          'عدد از خانه‌های باقی‌مانده بیشتر بود؛ مهره حرکت نکرد.';
    } else {
      for (int step = 0; step < roll; step++) {
        await Future.delayed(
          const Duration(milliseconds: 100),
        );

        if (!_gameIsValid(gameId)) return;

        setState(() {
          _positions[player]++;
        });
      }

      final jump = _ladders[destination] ?? _snakes[destination];

      if (jump != null) {
        await Future.delayed(
          const Duration(milliseconds: 300),
        );

        if (!_gameIsValid(gameId)) return;

        final wasLadder = _ladders.containsKey(destination);

        setState(() {
          _positions[player] = jump;
        });

        result = wasLadder
            ? 'آفرین! مهره با نردبان بالا رفت.'
            : 'مراقب مار باش! مهره پایین رفت.';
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
        const extraTurn =
            'تاس ۶ بود؛ همین بازیکن دوباره تاس می‌ریزد.';
        _message = result.isEmpty
            ? extraTurn
            : '$result $extraTurn';
      } else {
        _currentPlayer = (player + 1) % _playerCount;
        final turn = 'نوبت ${_playerName(_currentPlayer)} است.';
        _message = result.isEmpty ? turn : '$result $turn';
      }

      _rolling = false;
    });

    _scheduleBot();
  }

  Widget _buildPlayers() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 7,
      runSpacing: 7,
      children: [
        for (int i = 0; i < _playerCount; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: i == _currentPlayer
                  ? _colors[i].withOpacity(0.16)
                  : Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: i == _currentPlayer
                    ? _colors[i]
                    : Colors.white,
                width: 2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x16000000),
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 7,
                  backgroundColor: _colors[i],
                ),
                const SizedBox(width: 6),
                Text(
                  '${_playerName(i)}: ${_persianNumber(_positions[i])}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  List<Offset> _pipOffsets(int value) {
    const center = Offset(0.5, 0.5);
    const topRight = Offset(0.70, 0.30);
    const bottomLeft = Offset(0.30, 0.70);
    const topLeft = Offset(0.30, 0.30);
    const bottomRight = Offset(0.70, 0.70);
    const middleRight = Offset(0.70, 0.50);
    const middleLeft = Offset(0.30, 0.50);

    switch (value) {
      case 1:
        return [center];
      case 2:
        return [topRight, bottomLeft];
      case 3:
        return [topRight, center, bottomLeft];
      case 4:
        return [topLeft, topRight, bottomLeft, bottomRight];
      case 5:
        return [
          topLeft,
          topRight,
          center,
          bottomLeft,
          bottomRight,
        ];
      default:
        return [
          topLeft,
          topRight,
          middleLeft,
          middleRight,
          bottomLeft,
          bottomRight,
        ];
    }
  }

  Widget _buildDice() {
    return Container(
      width: 66,
      height: 66,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 5,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;

          return Stack(
            children: [
              for (final point in _pipOffsets(_dice))
                Positioned(
                  left: point.dx * size.width - 4,
                  top: point.dy * size.height - 4,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF183D69),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildControls() {
    final canRoll =
        !_rolling && _winner == null && !_currentIsBot;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6D8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFFFD064),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          _buildDice(),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 54,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFF8A38),
                  foregroundColor: Colors.white,
                ),
                onPressed: canRoll ? _rollDice : null,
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
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'مار و پله',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'بازی جدید',
            onPressed: _rolling ? null : _showNewGameDialog,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFBDEEFF),
              Color(0xFFE8F8E4),
              Color(0xFFFFF1B5),
            ],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(13),
            children: [
              _buildPlayers(),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: Colors.white70,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  _message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF174D74),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SnakeLadderArtBoard(
                positions: List<int>.unmodifiable(_positions),
                playerColors: _colors,
              ),
              const SizedBox(height: 10),
              const Text(
                'با نردبان بالا برو و مراقب مارها باش؛ برای برد دقیقاً به ۱۰۰ برس',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF315B70),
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
      ),
    );
  }
}
