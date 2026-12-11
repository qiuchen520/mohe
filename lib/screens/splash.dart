import 'package:flutter/material.dart';

import '../config/animations.dart';
import '../config/app_strings.dart';

/// 启动页：应用名淡入（动画由父级状态机驱动推进）。
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: anim.splashFade,
      builder: (context, value, child) => Opacity(opacity: value, child: child),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              strings.appName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 40,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              strings.tagline,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
