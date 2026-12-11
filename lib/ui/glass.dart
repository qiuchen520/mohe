import 'dart:ui';

import 'package:flutter/material.dart';

import '../config/tokens.dart';

/// 玻璃基座：背景模糊 + 渐变 + 边缘高光 + 阴影。
/// 参数全部来自 tokens；调用方不写颜色/模糊值。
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
    final edge = dark ? tokens.glassEdgeDark : tokens.glassEdgeLight;
    final r = BorderRadius.circular(radius ?? tokens.radiusMd);

    return ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: r,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                base.withValues(alpha: alpha),
                base.withValues(alpha: alpha * 0.7),
                tokens.primaryBlue.withValues(alpha: dark ? 0.10 : 0.06),
              ],
            ),
            border: Border.all(
              color: edge.withValues(alpha: dark ? 0.45 : 0.65),
              width: 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 24,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: Stack(
            children: [
              // 顶部高光：让玻璃有"受光面"，而不是一块均匀色块
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: r,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        stops: const [0.0, 0.35, 1.0],
                        colors: [
                          Colors.white.withValues(alpha: dark ? 0.10 : 0.32),
                          Colors.transparent,
                          tokens.primaryBlue.withValues(alpha: 0.05),
                        ],
                      ),
                    ),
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
      ),
    );
  }
}
