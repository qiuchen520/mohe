import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../config/tokens.dart';

/// 玻璃基座：背景模糊 + 渐变 + 边缘高光 + 内亮 + 微色散 + 噪点。
/// 参数全部来自 tokens，调用方不写颜色/模糊值。
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius,
    this.padding,
    this.blurScale = 1.0,
  });

  final Widget child;
  final double? radius;
  final EdgeInsetsGeometry? padding;
  final double blurScale;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = dark ? tokens.glassTintDark : tokens.glassTintLight;
    final alpha = dark ? tokens.glassAlphaDark : tokens.glassAlphaLight;
    final blur = (dark ? tokens.blurDark : tokens.blurLight) * blurScale;
    final r = BorderRadius.circular(radius ?? tokens.radiusMd);

    return ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: r,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      base.withValues(alpha: alpha),
                      base.withValues(alpha: alpha * 0.72),
                      tokens.primaryBlue.withValues(alpha: dark ? 0.12 : 0.07),
                    ],
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x2E000000),
                      blurRadius: 26,
                      offset: Offset(0, 14),
                    ),
                  ],
                ),
              ),
            ),
            // 玻璃质感：边缘高光 / 内亮 / 色散 / 噪点 / 高光带
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _GlassSheen(dark: dark, radius: r),
                ),
              ),
            ),
            if (padding == null)
              child
            else
              Padding(padding: padding!, child: child),
          ],
        ),
      ),
    );
  }
}

class _GlassSheen extends CustomPainter {
  _GlassSheen({required this.dark, required this.radius});

  final bool dark;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = radius.toRRect(rect);

    // 1) 描边：左上白到右下透明的渐变，模拟受光边缘
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: dark ? 0.75 : 1.0),
          Colors.white.withValues(alpha: dark ? 0.18 : 0.35),
          Colors.white.withValues(alpha: dark ? 0.42 : 0.85),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(rect);
    canvas.drawRRect(rrect, borderPaint);

    // 2) 内亮：贴近描边再收 1.5px，只保留顶部两侧
    final innerRect = rrect.deflate(1.6).outerRect;
    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: dark ? 0.40 : 0.75),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(innerRect);
    canvas.drawRRect(rrect.deflate(1.6), innerPaint);

    // 2.5) 外圈柔光：让玻璃边缘在浅色背景上也有轮廓
    final halo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = tokens.primaryBlue.withValues(alpha: dark ? 0.10 : 0.14)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawRRect(rrect.inflate(1.5), halo);

    // 3) 微色散：左上冷色、右下暖色各一条细边（液态玻璃的彩色边缘感）
    final cool = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = const Color(0xFF7FB2FF).withValues(alpha: dark ? 0.28 : 0.35);
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawLine(const Offset(0, 2), Offset(size.width * 0.45, 0), cool);
    final warm = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = const Color(0xFFFFC48A).withValues(alpha: dark ? 0.18 : 0.28);
    canvas.drawLine(Offset(size.width, size.height - 2),
        Offset(size.width * 0.55, size.height), warm);
    canvas.restore();

    // 4) 斜向高光带
    final sheen = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: dark ? 0.10 : 0.24),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.45],
      ).createShader(rect);
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawRect(rect, sheen);
    canvas.restore();

    // 5) 噪点（固定种子，避免每帧抖动）
    final random = math.Random(7);
    final noise = Paint()..color = Colors.white.withValues(alpha: dark ? 0.05 : 0.10);
    final area = size.width * size.height;
    final dots = (area / 900).clamp(24, 220).toInt();
    for (var i = 0; i < dots; i++) {
      final dx = random.nextDouble() * size.width;
      final dy = random.nextDouble() * size.height;
      canvas.drawCircle(Offset(dx, dy), 0.7, noise);
    }
  }

  @override
  bool shouldRepaint(covariant _GlassSheen oldDelegate) =>
      oldDelegate.dark != dark || oldDelegate.radius != radius;
}
