package com.mohe.liquidui.config

/** 降级档位。组件只问"当前档位允许什么"，不自己判断性能。 */
enum class DegradeTier { HIGH, MID, LOW }

data class DegradeProfile(
    val tier: DegradeTier,
    val shaderEnabled: Boolean,      // 实时 AGSL 折射/色散
    val noiseEnabled: Boolean,       // 噪点
    val splitMorphEnabled: Boolean,  // 圆球分裂/粘连
    val fluidBackEnabled: Boolean,   // 流体返回键
    val helloStrokeEnabled: Boolean, // Hello 描边
    val listGlassStatic: Boolean,    // 列表用静态玻璃贴图
    val blurScale: Float,            // 模糊半径倍率
    val sampleEveryNFrames: Int,     // shader 采样间隔帧
    val animDurationScale: Float     // 动画时长倍率（0 = 立即完成，只保留状态变化）
)

/**
 * 唯一降级策略来源。
 * 改低端策略 → 只改这里，所有组件自动跟随。
 */
object DegradeConfig {
    val High = DegradeProfile(DegradeTier.HIGH, true, true, true, true, true, false, 1f, 1, 1f)
    val Mid = DegradeProfile(DegradeTier.MID, false, true, true, true, false, true, 0.6f, 2, 0.8f)
    val Low = DegradeProfile(DegradeTier.LOW, false, false, false, false, false, true, 0f, 4, 0f)

    fun forTier(tier: DegradeTier): DegradeProfile = when (tier) {
        DegradeTier.HIGH -> High
        DegradeTier.MID -> Mid
        DegradeTier.LOW -> Low
    }

    /**
     * 自动降档：系统"减少动态效果"直接映射到 MID/LOW，用户不必再进 App 设置。
     * @param animatorScale 系统动画倍率，0f 表示系统已关闭动画
     */
    fun resolve(
        manualTier: DegradeTier?,
        fps: Float,
        powerSave: Boolean,
        animatorScale: Float
    ): DegradeTier {
        manualTier?.let { return it } // 用户手动锁定优先
        if (animatorScale == 0f) return DegradeTier.LOW
        if (animatorScale < 1f) return DegradeTier.MID
        if (powerSave) return DegradeTier.MID
        if (fps > 0f && fps < 50f) return DegradeTier.MID
        return DegradeTier.HIGH
    }
}
