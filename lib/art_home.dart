import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ad_banner.dart';
import 'app_music.dart';
import 'memory_game.dart';
import 'snake_ladder.dart';
import 'tic_tac_toe.dart';

class ArtHomePage extends StatefulWidget {
  const ArtHomePage({super.key});

  @override
  State<ArtHomePage> createState() => _ArtHomePageState();
}

class _ArtHomePageState extends State<ArtHomePage> {
  // نسبت‌های این تصویر: 1184 × 2100
  static const double _designWidth = 1184;
  static const double _designHeight = 2100;

  bool _soundOn = true;

  void _openGame(Widget page) {
    // در مرحله بعد، صدای لمس دکمه‌ها اینجا اضافه می‌شود.
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => page,
      ),
    );
  }

  void _toggleSound() {
      void _toggleSound() {
       final newValue = !_soundOn;

    setState(() {
      _soundOn = newValue;
    });

    AppMusic.instance.setEnabled(newValue);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 900),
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
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('نه، بمان'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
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

  Widget _transparentButton({
    required Rect area,
    required String label,
    required VoidCallback onTap,
  }) {
    return Positioned.fromRect(
      rect: area,
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(60),
            splashColor: Colors.white.withOpacity(0.24),
            highlightColor: Colors.white.withOpacity(0.10),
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
              return Stack(
                fit: StackFit.expand,
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      'assets/images/home_screen.png',
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                  Positioned.fill(
                    child: FittedBox(
                      fit: BoxFit.fill,
                      child: SizedBox(
                        width: _designWidth,
                        height: _designHeight,
                        child: Stack(
                          children: [
                            _transparentButton(
                              area: const Rect.fromLTWH(
                                50,
                                480,
                                1080,
                                390,
                              ),
                              label: 'مار و پله',
                              onTap: () {
                                _openGame(
                                  const SnakeLadderPage(),
                                );
                              },
                            ),
                            _transparentButton(
                              area: const Rect.fromLTWH(
                                50,
                                885,
                                1080,
                                325,
                              ),
                              label: 'دوز',
                              onTap: () {
                                _openGame(
                                  const TicTacToePage(),
                                );
                              },
                            ),
                            _transparentButton(
                              area: const Rect.fromLTWH(
                                50,
                                1220,
                                1080,
                                335,
                              ),
                              label: 'بازی حافظه',
                              onTap: () {
                                _openGame(
                                  const MemoryGamePage(),
                                );
                              },
                            ),
                            _transparentButton(
                              area: const Rect.fromLTWH(
                                325,
                                1570,
                                535,
                                205,
                              ),
                              label: 'خروج از بازی',
                              onTap: _confirmExit,
                            ),
                            Positioned.fromRect(
                              rect: const Rect.fromLTWH(
                                985,
                                15,
                                180,
                                180,
                              ),
                              child: Semantics(
                                button: true,
                                label: 'تغییر وضعیت صدا',
                                child: Material(
                                  color: Colors.transparent,
                                  shape: const CircleBorder(),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: _toggleSound,
                                    child: Center(
                                      child: Icon(
                                        _soundOn
                                            ? Icons.volume_up
                                            : Icons.volume_off,
                                        size: 58,
                                        color: Colors.white,
                                        shadows: const [
                                          Shadow(
                                            color: Colors.black54,
                                            blurRadius: 6,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: SmartAdBanner(),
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
