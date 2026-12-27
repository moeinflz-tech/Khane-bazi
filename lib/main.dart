import 'package:flutter/material.dart';
import 'snake_ladder.dart';
import 'tic_tac_toe.dart';
import 'memory_game.dart';

void main() {
  runApp(const KhaneBaziApp());
}

class KhaneBaziApp extends StatelessWidget {
  const KhaneBaziApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'خانه‌بازی',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6D4CC2),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F6FF),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

      void openGame(BuildContext context, String title) {
    Widget page;
  void openGame(BuildContext context, String title) {
    Widget page;

    if (title == 'مار و پله') {
      page = const SnakeLadderPage();
    } else if (title == 'دوز') {
      page = const TicTacToePage();
    } else if (title == 'بازی حافظه') {
      page = const MemoryGamePage();
    } else {
      page = GamePlaceholder(title: title);
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => page,
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF7957D5),
                          Color(0xFF9B72E8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.white24,
                          child: Icon(
                            Icons.sports_esports,
                            color: Colors.white,
                            size: 34,
                          ),
                        ),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'خانه‌بازی',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'بازی کن و حالش را ببر!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'یک بازی انتخاب کن',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  GameCard(
                    title: 'مار و پله',
                    description: '۲ تا ۴ بازیکن • تاس و بازی با ربات',
                    icon: Icons.casino,
                    color: const Color(0xFFFF8A4C),
                    onTap: () => openGame(context, 'مار و پله'),
                  ),
                  GameCard(
                    title: 'دوز',
                    description: 'دو نفره یا بازی مقابل کامپیوتر',
                    icon: Icons.grid_on,
                    color: const Color(0xFF4D9DE0),
                    onTap: () => openGame(context, 'دوز'),
                  ),
                  GameCard(
                    title: 'بازی حافظه',
                    description: 'کارت‌های مشابه را پیدا کن',
                    icon: Icons.psychology,
                    color: const Color(0xFF45B69C),
                    onTap: () => openGame(context, 'بازی حافظه'),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE8FA),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.wifi_off,
                          color: Color(0xFF6D4CC2),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'بدون اینترنت، بدون ثبت‌نام و مناسب همه سنین',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const BottomAdBanner(),
          ],
        ),
      ),
    );
  }
}

class GameCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const GameCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        elevation: 1,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 31,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF716B7C),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_left,
                  color: Color(0xFF8B8495),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BottomAdBanner extends StatelessWidget {
  const BottomAdBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
      child: Container(
        height: 62,
        decoration: BoxDecoration(
          color: const Color(0xFFF0ECF8),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: const Color(0xFFCFC3E8),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image_outlined,
              color: Color(0xFF8065B5),
            ),
            SizedBox(width: 8),
            Text(
              'محل نمایش تبلیغ • عکس یا GIF',
              style: TextStyle(
                color: Color(0xFF6C5A8D),
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GamePlaceholder extends StatelessWidget {
  final String title;

  const GamePlaceholder({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
      ),
      body: const SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.construction,
                  size: 70,
                  color: Color(0xFF8A70C4),
                ),
                SizedBox(height: 18),
                Text(
                  'این بازی در مرحله بعد فعال می‌شود',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
