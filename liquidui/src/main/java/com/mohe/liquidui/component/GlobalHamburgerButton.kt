package com.mohe.liquidui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.requiredSize
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.mohe.liquidui.config.AppStrings
import com.mohe.liquidui.theme.LocalTokens

/** 三条横线图形（蓝底白线体系的一部分，供汉堡与 morph 复用）。 */
@Composable
fun HamburgerGlyph(
    modifier: Modifier = Modifier,
    barColor: Color = Color.White,
    barWidth: Float = 18f,
    barHeight: Float = 2.2f,
    gap: Float = 4.2f
) {
    Column(
        modifier = modifier,
        verticalArrangement = Arrangement.spacedBy(gap.dp),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        repeat(3) {
            Box(
                Modifier
                    .width(barWidth.dp)
                    .size(width = barWidth.dp, height = barHeight.dp)
                    .background(barColor, RoundedCornerShape(barHeight.dp))
            )
        }
    }
}

/**
 * 左上角常驻汉堡。消费：LocalTokens + AppStrings。
 * 只负责视觉与点击；分裂/面板由 SplitMorphMenuPanel 负责（M3）。
 */
@Composable
fun GlobalHamburgerButton(
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    contentDescription: String = AppStrings.Default.appName
) {
    val tokens = LocalTokens.current
    val interaction = remember { MutableInteractionSource() }
    Box(
        modifier = modifier
            .requiredSize(tokens.hamburgerSizeDp.dp)
            .shadow(14.dp, CircleShape, clip = false)
            .clip(CircleShape)
            .background(Color(tokens.primaryBlue))
            .semantics { this.contentDescription = contentDescription }
            .clickable(
                interactionSource = interaction,
                indication = null,
                role = Role.Button,
                onClick = onClick
            ),
        contentAlignment = Alignment.Center
    ) {
        HamburgerGlyph()
    }
}
