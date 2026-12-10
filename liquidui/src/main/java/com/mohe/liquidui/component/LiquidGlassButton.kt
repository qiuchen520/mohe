package com.mohe.liquidui.component

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.mohe.liquidui.config.InteractionSpec
import com.mohe.liquidui.config.Springs
import com.mohe.liquidui.glass.LiquidGlassSurface
import com.mohe.liquidui.theme.LocalGlassTheme
import com.mohe.liquidui.theme.LocalTokens

/**
 * 玻璃按钮。消费：LocalTokens + LocalGlassTheme + InteractionSpec。
 * 禁止在调用方写缩放/高光数值。
 */
@Composable
fun LiquidGlassButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    contentDescription: String = text,
    enabled: Boolean = true,
    contentPadding: PaddingValues = PaddingValues(horizontal = 20.dp, vertical = 14.dp)
) {
    val tokens = LocalTokens.current
    val theme = LocalGlassTheme.current
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale by animateFloatAsState(
        targetValue = if (pressed) InteractionSpec.tokens.pressScale else 1f,
        animationSpec = spring(
            dampingRatio = Springs.Snappy.dampingRatio,
            stiffness = Springs.Snappy.stiffness
        ),
        label = "glassButtonScale"
    )

    LiquidGlassSurface(
        modifier = modifier
            .graphicsLayer { scaleX = scale; scaleY = scale }
            .defaultMinSize(minHeight = tokens.touchTargetMinDp.dp)
            .semantics { this.contentDescription = contentDescription }
            .clickable(
                enabled = enabled,
                interactionSource = interaction,
                indication = null,
                role = Role.Button,
                onClick = onClick
            )
    ) {
        Box(Modifier.padding(contentPadding), contentAlignment = Alignment.Center) {
            Text(
                text = text,
                color = Color(theme.textPrimary).copy(alpha = if (enabled) 1f else 0.5f),
                fontWeight = FontWeight.SemiBold
            )
        }
    }
}

/** 主色实心按钮（登录/发送等单一主操作）。 */
@Composable
fun PrimaryLiquidButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true
) {
    val tokens = LocalTokens.current
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale by animateFloatAsState(
        targetValue = if (pressed) InteractionSpec.tokens.pressScale else 1f,
        animationSpec = spring(
            dampingRatio = Springs.Snappy.dampingRatio,
            stiffness = Springs.Snappy.stiffness
        ),
        label = "primaryButtonScale"
    )
    Box(
        modifier = modifier
            .graphicsLayer { scaleX = scale; scaleY = scale }
            .defaultMinSize(minHeight = tokens.touchTargetMinDp.dp)
            .clip(RoundedCornerShape(tokens.radiusPillDp.dp))
            .background(Color(tokens.primaryBlue), RoundedCornerShape(tokens.radiusPillDp.dp))
            .clickable(
                enabled = enabled,
                interactionSource = interaction,
                indication = null,
                role = Role.Button,
                onClick = onClick
            ),
        contentAlignment = Alignment.Center
    ) {
        Box(
            modifier = Modifier
                .defaultMinSize(minHeight = tokens.touchTargetMinDp.dp)
                .padding(horizontal = 28.dp, vertical = 14.dp),
            contentAlignment = Alignment.Center
        ) {
            Text(
                text = text,
                color = Color(tokens.onPrimary).copy(alpha = if (enabled) 1f else 0.6f),
                fontWeight = FontWeight.SemiBold
            )
        }
    }
}
