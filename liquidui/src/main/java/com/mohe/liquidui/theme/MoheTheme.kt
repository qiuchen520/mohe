package com.mohe.liquidui.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.graphics.Color
import com.mohe.liquidui.config.AppStrings
import com.mohe.liquidui.config.DegradeConfig
import com.mohe.liquidui.config.DegradeProfile
import com.mohe.liquidui.config.DegradeTier
import com.mohe.liquidui.config.GlassThemeSpec
import com.mohe.liquidui.config.GlassThemes
import com.mohe.liquidui.config.LiquidGlassTokens

/** 组件只读这些 Local，不判断深浅色、不判断性能。 */
val LocalGlassTheme = staticCompositionLocalOf<GlassThemeSpec> { GlassThemes.Light }
val LocalTokens = staticCompositionLocalOf<LiquidGlassTokens> { LiquidGlassTokens.Default }
val LocalDegrade = staticCompositionLocalOf<DegradeProfile> { DegradeConfig.High }
val LocalStrings = staticCompositionLocalOf<AppStrings> { AppStrings.Default }

/**
 * 唯一主题入口：令牌 → MaterialTheme + CompositionLocal。
 * 改主色只改 LiquidGlassTokens，这里不需要动。
 */
@Composable
fun MoheTheme(
    dark: Boolean = isSystemInDarkTheme(),
    tier: DegradeTier = DegradeTier.HIGH,
    strings: AppStrings = AppStrings.Default,
    content: @Composable () -> Unit
) {
    val spec = if (dark) GlassThemes.Dark else GlassThemes.Light
    val tokens = spec.tokens
    val profile = DegradeConfig.forTier(tier)

    val colorScheme = if (dark) {
        darkColorScheme(
            primary = Color(tokens.primaryBlue),
            onPrimary = Color(tokens.onPrimary),
            background = Color(0xFF07080B),
            onBackground = Color(tokens.textPrimaryDark),
            surface = Color(0xFF0E1014),
            onSurface = Color(tokens.textPrimaryDark),
            error = Color(tokens.danger)
        )
    } else {
        lightColorScheme(
            primary = Color(tokens.primaryBlue),
            onPrimary = Color(tokens.onPrimary),
            background = Color(0xFFF4F6FA),
            onBackground = Color(tokens.textPrimaryLight),
            surface = Color(0xFFFFFFFF),
            onSurface = Color(tokens.textPrimaryLight),
            error = Color(tokens.danger)
        )
    }

    CompositionLocalProvider(
        LocalGlassTheme provides spec,
        LocalTokens provides tokens,
        LocalDegrade provides profile,
        LocalStrings provides strings
    ) {
        MaterialTheme(colorScheme = colorScheme, typography = Typography(), content = content)
    }
}
