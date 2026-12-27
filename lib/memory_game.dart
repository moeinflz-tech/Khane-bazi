import 'dart:async';

import 'package:flutter/material.dart';

class MemoryGamePage extends StatefulWidget {
  const MemoryGamePage({super.key});

  @override
  State<MemoryGamePage> createState() => _MemoryGamePageState();
}

class _MemoryGamePageState extends State<MemoryGamePage> {
  static const List<IconData> _icons = [
    Icons.favorite,
    Icons.pets,
    Icons.star,
    Icons.rocket_launch,
    Icons.local_florist,
    Icons.cake,
    Icons.sports_soccer,
    Icons.music_note,
    Icons.directions_car,
    Icons.umbrella,
    Icons.anchor,
    Icons.lightbulb,
  ];

  List<_MemoryCard> _cards = [];
  final List<int> _open = [];

  Timer? _clock;
  Timer? _mismatchTimer;

  int _pairCount = 6;
  int _columns = 3;
  int _moves = 0;
  int _seconds = 0;
  bool _busy = false;
  bool _started = false;
  bool _won = false;

  @override
  void initState() {
    super.initState();
    _dealCards();
  }

  @override
  void dispose() {
    _clock?.cancel();
    _mismatchTimer?.cancel();
    super.dispose();
  }

  void _dealCards() {
    final selectedIcons = _icons.take(_pairCount);

    _cards = [
      for (final icon in selectedIcons) ...[
        _MemoryCard(icon),
        _MemoryCard(icon),
      ],
    ]..shuffle();

    _open.clear();
    _moves = 0;
    _seconds = 0;
    _busy = false;
    _started = false;
    _won = false;
  }

  void _restart() {
    _clock?.cancel();
    _mismatchTimer?.cancel();

    setState(() {
      _dealCards();
    });
  }

  void _changeDifficulty(int pairs) {
    _clock?.cancel();
    _mismatchTimer?.cancel();

    setState(() {
      _pairCount = pairs;
      _columns = pairs == 6 ? 3 : 4;
      _dealCards();
    });
  }

  void _startClock() {
    if (_started) return;

    _started = true;
    _clock = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        _seconds++;
      });
    });
  }

  void _tapCard(int index) {
    if (_busy ||
        _won ||
        _cards[index].matched ||
        _open.contains(index)) {
      return;
    }

    if (!_started) {
      _startClock();
    }

    setState(() {
      _open.add(index);

      if (_open.length == 2) {
        _moves++;
      }
    });

    if (_open.length != 2) return;

    final first = _open[0];
    final second = _open[1];

    if (_cards[first].icon == _cards[second].icon) {
      setState(() {
        _cards[first].matched = true;
        _cards[second].matched = true;
        _open.clear();

        if (_cards.every((card) => card.matched)) {
          _won = true;
        }
      });

      if (_won) {
        _clock?.cancel();
      }

      return;
    }

    setState(() {
      _busy = true;
    });

    _mismatchTimer = Timer(const Duration(milliseconds: 800), () {
      if (!mounted) return;

      setState(() {
        _open.clear();
        _busy = false;
      });
    });
  }

  int get _matchedPairs {
    return _cards.where((card) => card.matched).length ~/ 2;
  }

  String get _time {
    final minutes = (_seconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Widget _statBox(String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF716B7C),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6D4CC2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _difficultyChip(String title, int pairs) {
    return ChoiceChip(
      label: Text(title),
      selected: _pairCount == pairs,
      onSelected: (_) => _changeDifficulty(pairs),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('بازی حافظه'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 7,
              children: [
                _difficultyChip('آسان', 6),
                _difficultyChip('متوسط', 8),
                _difficultyChip('سخت', 12),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _statBox('حرکت‌ها', '$_moves'),
                const SizedBox(width: 7),
                _statBox('زمان', _time),
                const SizedBox(width: 7),
                _statBox(
                  'جفت‌ها',
                  '$_matchedPairs از $_pairCount',
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              _won
                  ? 'آفرین! همه کارت‌ها را در $_moves حرکت پیدا کردی 🎉'
                  : 'کارت‌های مشابه را پیدا کن',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            Directionality(
              textDirection: TextDirection.ltr,
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _columns,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 0.82,
                ),
                itemCount: _cards.length,
                itemBuilder: (context, index) {
                  final card = _cards[index];
                  final visible =
                      card.matched || _open.contains(index);

                  final Color background = card.matched
                      ? const Color(0xFFDDF5E9)
                      : visible
                          ? const Color(0xFFEDE8FA)
                          : const Color(0xFF7957D5);

                  return Material(
                    color: background,
                    borderRadius: BorderRadius.circular(14),
                    elevation: 1,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _tapCard(index),
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          child: visible
                              ? Icon(
                                  card.icon,
                                  key: ValueKey('open-$index'),
                                  size: 34,
                                  color: card.matched
                                      ? const Color(0xFF249B78)
                                      : const Color(0xFF6D4CC2),
                                )
                              : Icon(
                                  Icons.question_mark,
                                  key: ValueKey('closed-$index'),
                                  size: 30,
                                  color: Colors.white,
                                ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _restart,
              icon: const Icon(Icons.replay),
              label: const Text('بازی جدید'),
            ),
            const SizedBox(height: 8),
            const Text(
              'آسان: ۱۲ کارت • متوسط: ۱۶ کارت • سخت: ۲۴ کارت',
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

class _MemoryCard {
  final IconData icon;
  bool matched = false;

  _MemoryCard(this.icon);
}
