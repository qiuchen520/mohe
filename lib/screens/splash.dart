import 'package:flutter/material.dart';

import '../config/animations.dart';
import '../config/app_strings.dart';
import '../ui/brand_logo.dart';

/// 开屏：图标弹入 + 手写字标逐笔显现 + 标语淡入。
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: anim.splashIn,
  )..forward();

  late final Animation<double> _logoIn = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
  );
  late final Animation<double> _logoFade = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
  );
  late final Animation<double> _taglineIn = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: _logoFade,
            child: ScaleTransition(
              scale: Tween(begin: 0.82, end: 1.0).animate(_logoIn),
              child: const BrandLogo(size: 116),
            ),
          ),
          const SizedBox(height: 22),
          const BrandWordmark(size: 46, color: Color(0xFF101114)),
          const SizedBox(height: 12),
          FadeTransition(
            opacity: _taglineIn,
            child: Text(
              strings.tagline,
              style: TextStyle(
                color: const Color(0x99000000),
                fontSize: 12,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
