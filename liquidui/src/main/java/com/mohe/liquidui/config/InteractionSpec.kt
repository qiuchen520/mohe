package com.mohe.liquidui.config

/**
 * 所有可点控件的统一反馈参数。
 * 组件禁止各写一套缩放/高光数值。
 */
data class InteractionTokens(
    val pressScale: Float = 0.96f,
    val listItemPressScale: Float = 0.99f,
    val highlightAlpha: Float = 0.18f,
    val rippleEnabled: Boolean = true,
    val hapticEnabledByDefault: Boolean = true,
    val hapticOnSend: Boolean = true,
    val hapticOnBack: Boolean = true
) {
    companion object { val Default = InteractionTokens() }
}

object InteractionSpec {
    val tokens: InteractionTokens = InteractionTokens.Default
}
