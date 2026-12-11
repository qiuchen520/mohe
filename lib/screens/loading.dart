import 'package:flutter/material.dart';

import '../config/app_strings.dart';
import '../config/tokens.dart';
import '../ui/brand_logo.dart';

/// 进入前的加载画面：图标呼吸 + 三点流光 + 文案。
class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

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
          ScaleTransition(
            scale: Tween(begin: 0.96, end: 1.04).animate(
              CurvedAnimation(parent: _c, curve: Curves.easeInOut),
            ),
            child: const BrandLogo(size: 72),
          ),
          const SizedBox(height: 26),
          AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (i) {
                  final phase = ((_c.value + i * 0.22) % 1.0);
                  final glow = (1 - (phase - 0.5).abs() * 2).clamp(0.0, 1.0);
                  return Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tokens.primaryBlue.withValues(alpha: 0.25 + glow * 0.75),
                    ),
                  );
                }),
              );
            },
          ),
          const SizedBox(height: 14),
          Text(
            strings.loginLoading,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
          ),
        ],
      ),
    );
  }
}
