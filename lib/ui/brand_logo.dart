import 'package:flutter/material.dart';

import '../config/tokens.dart';

/// 品牌标识：应用图标本体（手绘风），登录页 / 开屏 / 加载共用。
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.26),
        boxShadow: const [
          BoxShadow(color: Color(0x4D000000), blurRadius: 30, offset: Offset(0, 14)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/branding/app_icon.jpg',
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        semanticLabel: '墨盒',
      ),
    );
  }
}

/// 手写体字标，带"书写"扫光（类似手写逐笔出现）。
class BrandWordmark extends StatefulWidget {
  const BrandWordmark({super.key, this.size = 44, this.color = Colors.white});

  final double size;
  final Color color;

  @override
  State<BrandWordmark> createState() => _BrandWordmarkState();
}

class _BrandWordmarkState extends State<BrandWordmark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final p = _c.value;
        final end = (p * 1.25).clamp(0.0, 1.0);
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [widget.color, widget.color, Colors.transparent],
            stops: [0.0, (end - 0.02).clamp(0.0, 1.0), end],
          ).createShader(rect),
          child: child,
        );
      },
      child: Text(
        '墨盒',
        style: TextStyle(
          fontFamily: tokens.handFont,
          fontSize: widget.size,
          color: widget.color,
          letterSpacing: 2,
        ),
      ),
    );
  }
}
