package com.mohe.liquidui.config

/** spring 参数令牌。 */
data class SpringToken(val dampingRatio: Float, val stiffness: Float)

/**
 * 全部动画时长的唯一来源。
 * 改登录 morph 时长 → 只改 [loginLogoOutMs] 等字段，全局一致。
 * 低档位用 [DurationScale] 统一压缩或归零（见 DegradeProfile.animDurationScale）。
 */
data class AnimationTokens(
    // 登录 morph
    val loginLogoOutMs: Int = 400,
    val inputFadeMs: Int = 250,
    val orbMorphMs: Int = 320,
    val hamburgerBarsMs: Int = 240,
    val flyToCornerMs: Int = 500,
    // 汉堡分裂 / i 面板
    val splitBeadMs: Int = 40,
    val splitStretchMs: Int = 120,
    val panelExpandMs: Int = 380,
    val panelCollapseMs: Int = 260,
    // 胖胶囊
    val pillMoveMs: Int = 260,
    val pillStretchMs: Int = 120,
    // 灵动岛
    val helloStrokeMs: Int = 1400,
    val islandExpandMs: Int = 320,
    val islandShrinkDelayMs: Int = 1800,
    // 输入区
    val composerRotateMs: Int = 220,
    val composerLiftMs: Int = 260,
    val composerPanelMs: Int = 300,
    // 流体返回
    val fluidTurnMs: Int = 9000,
    val fluidInvertMs: Int = 100,
    val backSettleMs: Int = 300,
    // 全局点击
    val pressInMs: Int = 90,
    val pressOutMs: Int = 160,
    val tapHighlightMs: Int = 120
) {
    companion object { val Default = AnimationTokens() }
}

/** 标准 spring；组件按语义选，不各写一套。 */
object Springs {
    val Standard = SpringToken(0.80f, 380f)
    val Snappy = SpringToken(0.72f, 420f)
    val Gentle = SpringToken(0.90f, 300f)
    val Fluid = SpringToken(0.85f, 380f)
}

object AnimationSpec {
    val tokens: AnimationTokens = AnimationTokens.Default
}
