package com.mohe.liquidui.config

/**
 * 视觉令牌唯一来源（Single Source of Truth）。
 *
 * 规则：组件里禁止出现颜色字面量 / dp 魔法数 / alpha 常量；全部从这里取。
 * 改主色 → 只改 [primaryBlue] 一处，汉堡、发送键、返回键、灵动岛同步变化。
 *
 * 颜色用 ARGB Long 表示（0xAARRGGBB），UI 层用 Color(argb) 转换，保持本模块不依赖 Compose。
 * 尺寸用 Float 表示 dp，动画用毫秒 Int。
 */
data class LiquidGlassTokens(
    // ── 主色与文字（浅色 / 深色各一套） ──
    val primaryBlue: Long = 0xFF2F80FF,
    val onPrimary: Long = 0xFFFFFFFF,
    val textPrimaryLight: Long = 0xFF101114,
    val textPrimaryDark: Long = 0xFFF2F4F8,
    val textSecondaryLight: Long = 0xB3101114,
    val textSecondaryDark: Long = 0xB3F2F4F8,
    val danger: Long = 0xFFFF453A,
    val success: Long = 0xFF30D158,

    // ── 玻璃表面 ──
    val glassTintLight: Long = 0x99FFFFFF,
    val glassTintDark: Long = 0x1FFFFFFF,
    val glassEdgeLight: Long = 0xCCFFFFFF,
    val glassEdgeDark: Long = 0x33FFFFFF,
    val glassShadow: Long = 0x33000000,

    // ── 几何 ──
    val radiusSmDp: Float = 12f,
    val radiusMdDp: Float = 20f,
    val radiusLgDp: Float = 28f,
    val radiusPillDp: Float = 999f,
    val hamburgerSizeDp: Float = 48f,
    val islandHeightDp: Float = 36f,
    val composerHeightDp: Float = 52f,
    val panelGapDp: Float = 10f,
    val touchTargetMinDp: Float = 48f,

    // ── 材质参数（深浅色分开配，不是简单反色） ──
    val blurRadiusLightDp: Float = 24f,
    val blurRadiusDarkDp: Float = 28f,
    val refractionLight: Float = 0.06f,
    val refractionDark: Float = 0.045f,
    val chromaticLight: Float = 0.004f,
    val chromaticDark: Float = 0.003f,
    val noiseLight: Float = 0.030f,
    val noiseDark: Float = 0.045f,
    val highlightLight: Float = 0.25f,
    val highlightDark: Float = 0.35f,
    val glassAlphaLight: Float = 0.72f,
    val glassAlphaDark: Float = 0.56f,

    // ── 流体返回键反色阈值（分主题，避免深色下三角看不清） ──
    val invertLowLight: Float = 0.45f,
    val invertHighLight: Float = 0.55f,
    val invertLowDark: Float = 0.50f,
    val invertHighDark: Float = 0.62f
) {
    companion object {
        /** 唯一实例；换主题 = 换这套值，不改组件。 */
        val Default = LiquidGlassTokens()
    }
}
