import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../config/tokens.dart';

/// 玻璃基座。所有参数来自 [tokens.glass]（单一入口），组件不再各写数值。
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
    final style = dark ? tokens.glassDark : tokens.glass;
    final base = dark ? tokens.glassTintDark : tokens.glassTintLight;
    final r = BorderRadius.circular(radius ?? style.radius);

    return ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: style.blur * blurScale,
          sigmaY: style.blur * blurScale,
        ),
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
                      base.withValues(alpha: style.alpha),
                      base.withValues(alpha: style.alpha * 0.72),
                      tokens.primaryBlue.withValues(alpha: dark ? 0.12 : 0.07),
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _GlassSheen(style: style, radius: r, dark: dark)),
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
  _GlassSheen({required this.style, required this.radius, required this.dark});

  final GlassStyle style;
  final BorderRadius radius;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = radius.toRRect(rect);

    // 外圈柔光：让玻璃在浅色背景上立起来
    final halo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = style.haloBlur
      ..color = tokens.primaryBlue.withValues(alpha: style.haloAlpha)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, style.haloBlur);
    canvas.drawRRect(rrect.inflate(1.5), halo);

    // 主描边：左上受光 → 右下补光
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = style.borderWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: style.borderTop),
          Colors.white.withValues(alpha: 0.12),
          Colors.white.withValues(alpha: style.borderBottom),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(rect);
    canvas.drawRRect(rrect, borderPaint);

    // 内层亮线：只保留顶部两侧
    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: style.innerAlpha),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(rrect.deflate(1.6).outerRect);
    canvas.drawRRect(rrect.deflate(1.6), innerPaint);

    // 冷暖色散边缘
    canvas.save();
    canvas.clipRRect(rrect);
    final cool = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = tokens.dispersionCool.withValues(alpha: style.dispersionAlpha);
    canvas.drawLine(const Offset(0, 2), Offset(size.width * 0.45, 0), cool);
    final warm = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = tokens.dispersionWarm.withValues(alpha: style.dispersionAlpha * 0.8);
    canvas.drawLine(
      Offset(size.width, size.height - 2),
      Offset(size.width * 0.55, size.height),
      warm,
    );
    canvas.restore();

    // 斜向高光带
    final sheen = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: style.sheenAlpha),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.45],
      ).createShader(rect);
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawRect(rect, sheen);
    canvas.restore();

    // 噪点
    final random = math.Random(7);
    final noise = Paint()..color = Colors.white.withValues(alpha: style.noiseAlpha);
    final dots = ((size.width * size.height) / 900).clamp(24, 220).toInt();
    for (var i = 0; i < dots; i++) {
      canvas.drawCircle(
        Offset(random.nextDouble() * size.width, random.nextDouble() * size.height),
        0.7,
        noise,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GlassSheen oldDelegate) =>
      oldDelegate.dark != dark || oldDelegate.style != style || oldDelegate.radius != radius;
}
