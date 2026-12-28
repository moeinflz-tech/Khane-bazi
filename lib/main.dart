import 'package:flutter/material.dart';

import 'app_music.dart';
import 'art_home.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KhaneBaziApp());
}

class KhaneBaziApp extends StatefulWidget {
  const KhaneBaziApp({super.key});

  @override
  State<KhaneBaziApp> createState() => _KhaneBaziAppState();
}

class _KhaneBaziAppState extends State<KhaneBaziApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    Future<void>.delayed(
      const Duration(milliseconds: 250),
      () {
        AppMusic.instance.start();
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final foreground = state == AppLifecycleState.resumed;
    AppMusic.instance.setAppInForeground(foreground);
  }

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
      home: const ArtHomePage(),
    );
  }
}
