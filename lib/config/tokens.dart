import 'package:flutter/material.dart';

/// 视觉令牌唯一来源。组件禁止出现颜色/圆角/模糊的字面量。
class LiquidGlassTokens {
  const LiquidGlassTokens();

  // 主色与文字
  Color get primaryBlue => const Color(0xFF2F80FF);
  Color get onPrimary => const Color(0xFFFFFFFF);
  Color get textPrimaryLight => const Color(0xFF101114);
  Color get textPrimaryDark => const Color(0xFFF2F4F8);
  Color get textSecondaryLight => const Color(0xB3101114);
  Color get textSecondaryDark => const Color(0xB3F2F4F8);

  // 玻璃材质（浅色 / 深色分开配，不是简单反色）
  Color get glassTintLight => const Color(0xFFFFFFFF);
  Color get bgTop => const Color(0xFFFFFFFF);
  Color get bgMid => const Color(0xFFEFF7FF);
  Color get bgBottom => const Color(0xFFE3F0FF);
  Color get sunGlow => const Color(0xFFFFF1D6);
  Color get glassTintDark => const Color(0xFF20293A);
  Color get glassEdgeLight => const Color(0xE6FFFFFF);
  Color get glassEdgeDark => const Color(0x33FFFFFF);

  // 几何
  double get radiusSm => 12;
  double get radiusMd => 20;
  double get radiusLg => 28;
  double get radiusPill => 999;
  double get hamburgerSize => 48;
  double get touchTargetMin => 48;
  double get panelGap => 10;

  /// 手写体字族（OFL 授权，见 assets/fonts/OFL.txt）
  String get handFont => 'MoheHand';

  /// 内容最大宽度：手机上几乎满宽，平板/桌面/网页上居中不拉伸。
  double get maxContentWidth => 560;

  // 玻璃参数（深浅色不同）
  double get blurLight => 22;
  double get blurDark => 26;
  double get glassAlphaLight => 0.55;
  double get glassAlphaDark => 0.34;
  double get highlightLight => 0.55;
  double get highlightDark => 0.28;
}

const LiquidGlassTokens tokens = LiquidGlassTokens();
