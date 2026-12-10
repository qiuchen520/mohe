package com.mohe.liquidui.config

/** 主题模式。组件不判断深浅色，只读 [GlassThemeSpec]。 */
enum class GlassThemeMode { LIGHT, DARK, FOLLOW_SYSTEM }

/**
 * 一套主题 = 一套令牌 + 该主题下的材质选择。
 * 规则：组件禁止 `if (isDark)` 做视觉分支，一律从这里读。
 */
data class GlassThemeSpec(
    val mode: GlassThemeMode,
    val tokens: LiquidGlassTokens
) {
    val isDark: Boolean get() = mode == GlassThemeMode.DARK

    // 按主题解析材质参数，组件只拿到最终值
    val blurRadiusDp: Float get() = if (isDark) tokens.blurRadiusDarkDp else tokens.blurRadiusLightDp
    val refraction: Float get() = if (isDark) tokens.refractionDark else tokens.refractionLight
    val chromatic: Float get() = if (isDark) tokens.chromaticDark else tokens.chromaticLight
    val noise: Float get() = if (isDark) tokens.noiseDark else tokens.noiseLight
    val highlight: Float get() = if (isDark) tokens.highlightDark else tokens.highlightLight
    val glassAlpha: Float get() = if (isDark) tokens.glassAlphaDark else tokens.glassAlphaLight
    val textPrimary: Long get() = if (isDark) tokens.textPrimaryDark else tokens.textPrimaryLight
    val textSecondary: Long get() = if (isDark) tokens.textSecondaryDark else tokens.textSecondaryLight
    val glassTint: Long get() = if (isDark) tokens.glassTintDark else tokens.glassTintLight
    val glassEdge: Long get() = if (isDark) tokens.glassEdgeDark else tokens.glassEdgeLight
    val invertLow: Float get() = if (isDark) tokens.invertLowDark else tokens.invertLowLight
    val invertHigh: Float get() = if (isDark) tokens.invertHighDark else tokens.invertHighLight
}

object GlassThemes {
    val Light = GlassThemeSpec(GlassThemeMode.LIGHT, LiquidGlassTokens.Default)
    val Dark = GlassThemeSpec(GlassThemeMode.DARK, LiquidGlassTokens.Default)
}
