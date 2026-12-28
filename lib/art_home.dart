import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ad_banner.dart';
import 'memory_game.dart';
import 'snake_ladder.dart';
import 'tic_tac_toe.dart';

class ArtHomePage extends StatefulWidget {
  const ArtHomePage({super.key});

  @override
  State<ArtHomePage> createState() => _ArtHomePageState();
}

class _ArtHomePageState extends State<ArtHomePage> {
  static const double _designWidth = 941;
  static const double _designHeight = 1672;

  bool _soundOn = true;

  void _openGame(Widget page) {
    if (!_soundOn) return;

    // در مرحله بعد صدای لمس دکمه‌ها اینجا اضافه می‌شود.
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openSilently(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  void _toggleSound() {
    setState(() {
      _soundOn = !_soundOn;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 1),
          content: Text(
            _soundOn ? 'صدا روشن شد' : 'صدا خاموش شد',
            textAlign: TextAlign.center,
          ),
        ),
      );
  }

  Future<void> _confirmExit() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('خروج از بازی'),
          content: const Text('می‌خواهی از خانه‌بازی خارج شوی؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('نه، بمان'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('خروج'),
            ),
          ],
        );
      },
    );

    if (shouldExit == true) {
      await SystemNavigator.pop();
    }
  }

  Widget _gameButton({
    required Rect area,
    required String label,
    required Widget page,
  }) {
    return Positioned.fromRect(
      rect: area,
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(45),
            splashColor: Colors.white.withOpacity(0.28),
            highlightColor: Colors.white.withOpacity(0.12),
            onTap: () => _openSilently(page),
            child: Center(
              child: Text(
                '',
                semanticsLabel: label,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _soundButton() {
    return Positioned.fromRect(
      rect: const Rect.fromLTWH(785, 15, 135, 140),
      child: Material(
        color: Colors.black12,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _toggleSound,
          child: Center(
            child: Icon(
              _soundOn ? Icons.volume_up : Icons.volume_off,
              color: Colors.white,
              size: 54,
              shadows: const [
                Shadow(
                  color: Colors.black54,
                  blurRadius: 7,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _exitCover() {
    return Positioned.fromRect(
      rect: const Rect.fromLTWH(195, 1210, 550, 205),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: OverflowBox(
          maxWidth: _designWidth,
          maxHeight: _designHeight,
          alignment: Alignment.topLeft,
          child: Transform.translate(
            offset: const Offset(-195, -1210),
            child: SizedBox(
              width: _designWidth,
              height: _designHeight,
              child: Image.asset(
                'assets/images/home_screen.png',
                fit: BoxFit.fill,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _exitButton() {
    return Positioned.fromRect(
      rect: const Rect.fromLTWH(260, 1250, 420, 125),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(48),
          gradient: const LinearGradient(
            colors: [
              Color(0xFFFFB348),
              Color(0xFFE86D25),
            ],
          ),
          border: Border.all(
            color: const Color(0xFFFFE1A0),
            width: 4,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x887D3517),
              blurRadius: 8,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(48),
            onTap: _confirmExit,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.logout,
                  color: Colors.white,
                  size: 34,
                ),
                SizedBox(width: 10),
                Text(
                  'خروج',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        color: Colors.black45,
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _confirmExit();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF78BE45),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              final artHeight = width * _designHeight / _designWidth;
              final artScale = width / _designWidth;

              return Stack(
                fit: StackFit.expand,
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: artHeight.clamp(0.0, height),
                    child: Image.asset(
                      'assets/images/home_screen.png',
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                  Positioned.fill(
                    child: Transform.scale(
                      scale: artScale,
                      alignment: Alignment.topLeft,
                      child: SizedBox(
                        width: _designWidth,
                        height: _designHeight,
                        child: Stack(
                          children: [
                            _exitCover(),
                            _gameButton(
                              area: const Rect.fromLTWH(
                                35,
                                405,
                                865,
                                290,
                              ),
                              label: 'مار و پله',
                              page: const SnakeLadderPage(),
                            ),
                            _gameButton(
                              area: const Rect.fromLTWH(
                                35,
                                710,
                                865,
                                260,
                              ),
                              label: 'دوز',
                              page: const TicTacToePage(),
                            ),
                            _gameButton(
                              area: const Rect.fromLTWH(
                                35,
                                970,
                                865,
                                265,
                              ),
                              label: 'بازی حافظه',
                              page: const MemoryGamePage(),
                            ),
                            _soundButton(),
                            _exitButton(),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: const SmartAdBanner(),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
