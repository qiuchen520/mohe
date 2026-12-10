package com.mohe.liquidui.glass

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.mohe.liquidui.theme.LocalGlassTheme
import com.mohe.liquidui.theme.LocalTokens

/**
 * 玻璃基座（M1 静态版）：
 * 半透明渐变 + 边缘高光 + 外阴影 + 圆角裁剪。
 *
 * TODO(M2)：接入 Haze 背景采样与 AGSL（折射/色散/噪点/触摸光斑），
 * 参数从 LocalGlassTheme + LocalDegrade 读取，不改调用方。
 */
@Composable
fun LiquidGlassSurface(
    modifier: Modifier = Modifier,
    shape: Shape = RoundedCornerShape(LocalTokens.current.radiusMdDp.dp),
    contentPadding: Dp = 0.dp,
    content: @Composable BoxScope.() -> Unit
) {
    val theme = LocalGlassTheme.current
    val tokens = LocalTokens.current
    val base = Color(theme.glassTint)
    val edge = Color(theme.glassEdge)
    val alpha = theme.glassAlpha

    Box(
        modifier = modifier
            .shadow(elevation = 18.dp, shape = shape, clip = false)
            .clip(shape)
            .background(
                Brush.verticalGradient(
                    listOf(
                        base.copy(alpha = alpha),
                        base.copy(alpha = (alpha * 0.72f).coerceAtLeast(0.08f))
                    )
                )
            )
            .background(
                Brush.linearGradient(
                    listOf(
                        Color(tokens.primaryBlue).copy(alpha = 0.10f),
                        Color.Transparent
                    )
                )
            )
            .border(
                width = 1.dp,
                brush = Brush.linearGradient(
                    listOf(edge.copy(alpha = theme.highlight), edge.copy(alpha = 0.04f))
                ),
                shape = shape
            )
            .padding(contentPadding),
        content = content
    )
}
