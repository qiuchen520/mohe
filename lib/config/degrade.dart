/// 降级档位。组件只问"当前档位允许什么"。
enum DegradeTier { high, mid, low }

class DegradeProfile {
  const DegradeProfile({
    required this.tier,
    required this.shaderEnabled,
    required this.noiseEnabled,
    required this.splitMorphEnabled,
    required this.fluidBackEnabled,
    required this.blurScale,
    required this.animDurationScale,
  });

  final DegradeTier tier;
  final bool shaderEnabled;
  final bool noiseEnabled;
  final bool splitMorphEnabled;
  final bool fluidBackEnabled;
  final double blurScale;
  final double animDurationScale;
}

class DegradeConfig {
  const DegradeConfig();

  static const DegradeProfile high = DegradeProfile(
    tier: DegradeTier.high,
    shaderEnabled: true,
    noiseEnabled: true,
    splitMorphEnabled: true,
    fluidBackEnabled: true,
    blurScale: 1.0,
    animDurationScale: 1.0,
  );

  static const DegradeProfile mid = DegradeProfile(
    tier: DegradeTier.mid,
    shaderEnabled: false,
    noiseEnabled: true,
    splitMorphEnabled: true,
    fluidBackEnabled: true,
    blurScale: 0.6,
    animDurationScale: 0.8,
  );

  static const DegradeProfile low = DegradeProfile(
    tier: DegradeTier.low,
    shaderEnabled: false,
    noiseEnabled: false,
    splitMorphEnabled: false,
    fluidBackEnabled: false,
    blurScale: 0.0,
    animDurationScale: 0.0,
  );

  static DegradeProfile profileFor(DegradeTier tier) {
    switch (tier) {
      case DegradeTier.high:
        return high;
      case DegradeTier.mid:
        return mid;
      case DegradeTier.low:
        return low;
    }
  }

  /// 自动降档：系统"减少动态效果"直接映射到中/低档。
  static DegradeTier resolve({
    DegradeTier? manual,
    double fps = 60,
    bool powerSave = false,
    bool reduceMotion = false,
  }) {
    if (manual != null) return manual;
    if (reduceMotion) return DegradeTier.low;
    if (powerSave) return DegradeTier.mid;
    if (fps > 0 && fps < 50) return DegradeTier.mid;
    return DegradeTier.high;
  }
}
