import 'package:flutter/material.dart';

/// 全局玻璃样式：**只改这一个对象，所有玻璃一起变**。
class GlassStyle {
  const GlassStyle({
    this.alpha = 0.55,
    this.blur = 22,
    this.radius = 20,
    this.borderWidth = 2.2,
    this.borderTop = 1.0,
    this.borderBottom = 0.35,
    this.innerAlpha = 0.75,
    this.haloAlpha = 0.14,
    this.haloBlur = 6,
    this.sheenAlpha = 0.24,
    this.noiseAlpha = 0.10,
    this.dispersionAlpha = 0.32,
  });

  /// 玻璃填充不透明度
  final double alpha;

  /// 背景模糊半径
  final double blur;

  /// 默认圆角
  final double radius;

  /// 主描边宽度
  final double borderWidth;

  /// 左上受光强度（0-1）
  final double borderTop;

  /// 右下补光强度（0-1）
  final double borderBottom;

  /// 内层亮线强度
  final double innerAlpha;

  /// 外圈柔光强度
  final double haloAlpha;

  /// 外圈柔光模糊半径
  final double haloBlur;

  /// 斜向高光带强度
  final double sheenAlpha;

  /// 噪点强度
  final double noiseAlpha;

  /// 冷暖色散边缘强度
  final double dispersionAlpha;

  GlassStyle copyWith({
    double? alpha,
    double? blur,
    double? radius,
    double? borderWidth,
    double? borderTop,
    double? borderBottom,
    double? innerAlpha,
    double? haloAlpha,
    double? haloBlur,
    double? sheenAlpha,
    double? noiseAlpha,
    double? dispersionAlpha,
  }) {
    return GlassStyle(
      alpha: alpha ?? this.alpha,
      blur: blur ?? this.blur,
      radius: radius ?? this.radius,
      borderWidth: borderWidth ?? this.borderWidth,
      borderTop: borderTop ?? this.borderTop,
      borderBottom: borderBottom ?? this.borderBottom,
      innerAlpha: innerAlpha ?? this.innerAlpha,
      haloAlpha: haloAlpha ?? this.haloAlpha,
      haloBlur: haloBlur ?? this.haloBlur,
      sheenAlpha: sheenAlpha ?? this.sheenAlpha,
      noiseAlpha: noiseAlpha ?? this.noiseAlpha,
      dispersionAlpha: dispersionAlpha ?? this.dispersionAlpha,
    );
  }
}

/// 视觉令牌唯一来源。组件禁止出现颜色/圆角/模糊的字面量。
class LiquidGlassTokens {
  const LiquidGlassTokens();

  // ==== 全局玻璃：改 here 就全局生效 ====
  GlassStyle get glass => const GlassStyle();
  GlassStyle get glassDark => const GlassStyle(alpha: 0.34, blur: 26, borderTop: 0.45, innerAlpha: 0.4);

  // 主色与文字
  Color get primaryBlue => const Color(0xFF2F80FF);
  Color get onPrimary => const Color(0xFFFFFFFF);
  Color get textPrimaryLight => const Color(0xFF101114);
  Color get textPrimaryDark => const Color(0xFFF2F4F8);
  Color get textSecondaryLight => const Color(0xB3101114);
  Color get textSecondaryDark => const Color(0xB3F2F4F8);

  // 玻璃底色
  Color get glassTintLight => const Color(0xFFFFFFFF);
  Color get glassTintDark => const Color(0xFF20293A);
  Color get glassEdgeLight => const Color(0xFFFFFFFF);
  Color get glassEdgeDark => const Color(0x33FFFFFF);
  Color get dispersionCool => const Color(0xFF7FB2FF);
  Color get dispersionWarm => const Color(0xFFFFC48A);

  // 页面背景
  Color get bgTop => const Color(0xFFFFFFFF);
  Color get bgMid => const Color(0xFFEFF7FF);
  Color get bgBottom => const Color(0xFFE3F0FF);
  Color get sunGlow => const Color(0xFFFFF1D6);

  // 几何（非玻璃专用的尺寸）
  double get radiusSm => 12;
  double get radiusMd => 20;
  double get radiusLg => 26;
  double get radiusPill => 999;
  double get hamburgerSize => 48;
  double get touchTargetMin => 48;
  double get panelWidth => 68;

  /// 手写体字族（OFL 授权，见 assets/fonts/OFL.txt）
  String get handFont => 'MoheHand';

  /// 内容最大宽度
  double get maxContentWidth => 560;
}

const LiquidGlassTokens tokens = LiquidGlassTokens();
