import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SmartAdBanner extends StatefulWidget {
  const SmartAdBanner({super.key});

  @override
  State<SmartAdBanner> createState() => _SmartAdBannerState();
}

class _SmartAdBannerState extends State<SmartAdBanner> {
  static const List<String> _paths = [
    'assets/ads/banner.gif',
    'assets/ads/banner.png',
    'assets/ads/banner.jpg',
    'assets/ads/banner.jpeg',
  ];

  late final Future<String?> _bannerPath;

  @override
  void initState() {
    super.initState();
    _bannerPath = _findBanner();
  }

  Future<String?> _findBanner() async {
    for (final path in _paths) {
      try {
        await rootBundle.load(path);
        return path;
      } catch (_) {
        // این فایل وجود ندارد؛ فایل بعدی بررسی می‌شود.
      }
    }

    return null;
  }

  Widget _placeholder() {
    return const Row(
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
      child: Container(
        height: 62,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFFF0ECF8),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: const Color(0xFFCFC3E8),
          ),
        ),
        child: FutureBuilder<String?>(
          future: _bannerPath,
          builder: (context, snapshot) {
            final path = snapshot.data;

            if (path == null) {
              return _placeholder();
            }

            return Image.asset(
              path,
              width: double.infinity,
              height: 62,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (context, error, stackTrace) {
                return _placeholder();
              },
            );
          },
        ),
      ),
    );
  }
}
