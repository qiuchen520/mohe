package com.mohe.shell

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.animation.expandVertically
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.shrinkVertically
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.requiredSize
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.mohe.liquidui.component.HamburgerGlyph
import com.mohe.liquidui.config.DegradeTier
import com.mohe.liquidui.config.MenuConfig
import com.mohe.liquidui.config.Springs
import com.mohe.liquidui.glass.LiquidGlassSurface
import com.mohe.liquidui.theme.LocalGlassTheme
import com.mohe.liquidui.theme.LocalStrings
import com.mohe.liquidui.theme.LocalTokens
import com.mohe.liquidui.theme.MoheTheme
import com.mohe.shell.pages.HomePage

/** 应用阶段。见 docs/COMMAND.md §5 状态机。 */
enum class AppPhase { Splash, Login, Authenticating, Ready }

/**
 * 墨盒根节点：状态机 + 全局汉堡 + 占位主页。
 * 消费：MoheTheme / LocalStrings / LocalTokens / Springs，不写死颜色和时长。
 */
@Composable
fun MoheRoot(tier: DegradeTier = DegradeTier.HIGH) {
    MoheTheme(tier = tier) {
        var phase by rememberSaveable { mutableStateOf(AppPhase.Splash) }
        var nickname by rememberSaveable { mutableStateOf("") }
        var menuOpen by rememberSaveable { mutableStateOf(false) }
        val tokens = LocalTokens.current

        val background = Brush.verticalGradient(
            listOf(Color(0xFF070B14), Color(0xFF101B33), Color(0xFF070B14))
        )

        Box(Modifier.fillMaxSize().background(background)) {
            AnimatedContent(
                targetState = phase,
                transitionSpec = { fadeIn(tween(380)) togetherWith fadeOut(tween(280)) },
                label = "phase"
            ) { current ->
                when (current) {
                    AppPhase.Splash -> SplashScreen(onFinished = { phase = AppPhase.Login })
                    AppPhase.Login -> LoginScreen(
                        nickname = nickname,
                        onNicknameChange = { nickname = it },
                        onSubmit = { phase = AppPhase.Authenticating }
                    )
                    AppPhase.Authenticating -> AuthenticatingScreen(
                        onFinished = { phase = AppPhase.Ready }
                    )
                    AppPhase.Ready -> HomePage(nickname = nickname)
                }
            }

            // 全局汉堡：登录完成后从屏幕中央飞到左上角，成为常驻入口
            BoxWithConstraints(Modifier.fillMaxSize()) {
                val half = tokens.hamburgerSizeDp.dp / 2
                val targetX = if (phase == AppPhase.Ready) 16.dp else maxWidth / 2 - half
                val targetY = if (phase == AppPhase.Ready) 16.dp else maxHeight / 2 - half
                val x by animateDpAsState(
                    targetValue = targetX,
                    animationSpec = spring(
                        dampingRatio = Springs.Fluid.dampingRatio,
                        stiffness = Springs.Fluid.stiffness
                    ),
                    label = "hamburgerX"
                )
                val y by animateDpAsState(
                    targetValue = targetY,
                    animationSpec = spring(
                        dampingRatio = Springs.Fluid.dampingRatio,
                        stiffness = Springs.Fluid.stiffness
                    ),
                    label = "hamburgerY"
                )

                if (phase == AppPhase.Authenticating || phase == AppPhase.Ready) {
                    Box(Modifier.offset(x = x, y = y)) {
                        MorphHamburger(
                            collapsed = phase != AppPhase.Ready,
                            onClick = { if (phase == AppPhase.Ready) menuOpen = !menuOpen }
                        )
                    }
                }

                AnimatedVisibility(
                    visible = phase == AppPhase.Ready && menuOpen,
                    modifier = Modifier
                        .align(Alignment.TopStart)
                        .padding(start = 16.dp, top = 76.dp),
                    enter = fadeIn(tween(220)) + expandVertically(tween(280)),
                    exit = fadeOut(tween(180)) + shrinkVertically(tween(220))
                ) {
                    MenuPanelStub(onClose = { menuOpen = false })
                }
            }
        }
    }
}

/** 加载球（转圈）⇄ 蓝底白三横，同一个按钮的 morph 两端。 */
@Composable
private fun MorphHamburger(collapsed: Boolean, onClick: () -> Unit) {
    val tokens = LocalTokens.current
    val interaction = remember { MutableInteractionSource() }
    val spin = rememberInfiniteTransition(label = "spin")
    val angle by spin.animateFloat(
        initialValue = 0f,
        targetValue = 360f,
        animationSpec = infiniteRepeatable(tween(900, easing = LinearEasing)),
        label = "angle"
    )

    Box(
        modifier = Modifier
            .requiredSize(tokens.hamburgerSizeDp.dp)
            .shadow(16.dp, CircleShape, clip = false)
            .clip(CircleShape)
            .background(Color(tokens.primaryBlue))
            .clickable(
                interactionSource = interaction,
                indication = null,
                onClick = onClick
            ),
        contentAlignment = Alignment.Center
    ) {
        if (collapsed) {
            Box(
                Modifier
                    .size(20.dp)
                    .graphicsLayer { rotationZ = angle }
                    .border(2.dp, Color.White.copy(alpha = 0.9f), CircleShape)
            )
        } else {
            HamburgerGlyph()
        }
    }
}

/** 占位下拉面板（M3 换成 SplitMorphMenuPanel + PillPageIndicator）。 */
@Composable
private fun MenuPanelStub(onClose: () -> Unit) {
    val strings = LocalStrings.current
    val theme = LocalGlassTheme.current
    val tokens = LocalTokens.current

    LiquidGlassSurface(
        modifier = Modifier.widthIn(max = 280.dp),
        shape = RoundedCornerShape(tokens.radiusLgDp.dp),
        contentPadding = 8.dp
    ) {
        Column(Modifier.padding(horizontal = 8.dp, vertical = 6.dp)) {
            Text(
                text = strings.appName,
                color = Color(theme.textPrimary),
                fontSize = 15.sp,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.padding(horizontal = 10.dp, vertical = 8.dp)
            )
            MenuConfig.pages.forEach { page ->
                Text(
                    text = page.titleKey,
                    color = Color(theme.textSecondary),
                    fontSize = 11.sp,
                    modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp)
                )
                page.items.forEach { item ->
                    Box(
                        Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(tokens.radiusSmDp.dp))
                            .clickable { onClose() }
                            .padding(horizontal = 10.dp, vertical = 11.dp)
                    ) {
                        Text(
                            text = item.labelKey,
                            color = Color(theme.textPrimary),
                            fontSize = 14.sp
                        )
                    }
                }
            }
            Spacer(Modifier.height(4.dp))
        }
    }
}
