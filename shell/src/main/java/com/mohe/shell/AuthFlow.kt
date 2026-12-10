package com.mohe.shell

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.tween
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.mohe.liquidui.component.LiquidGlassInput
import com.mohe.liquidui.component.PrimaryLiquidButton
import com.mohe.liquidui.theme.LocalGlassTheme
import com.mohe.liquidui.theme.LocalStrings
import kotlinx.coroutines.delay

/** Splash：LOGO + 应用名，淡入后自动进入登录。 */
@Composable
fun SplashScreen(onFinished: () -> Unit) {
    val strings = LocalStrings.current
    val alpha = remember { Animatable(0f) }
    LaunchedEffect(Unit) {
        alpha.animateTo(1f, animationSpec = tween(600))
        delay(700)
        onFinished()
    }
    Box(Modifier.fillMaxSize().graphicsLayer { this.alpha = alpha.value }, contentAlignment = Alignment.Center) {
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
            Text(
                text = strings.appName,
                color = Color.White,
                fontSize = 40.sp,
                fontWeight = FontWeight.Bold
            )
            Spacer(Modifier.height(10.dp))
            Text(text = strings.tagline, color = Color.White.copy(alpha = 0.65f), fontSize = 14.sp)
        }
    }
}

/** 登录：网名 + 主色按钮。无真实账号，本地初始化。 */
@Composable
fun LoginScreen(
    nickname: String,
    onNicknameChange: (String) -> Unit,
    onSubmit: () -> Unit
) {
    val strings = LocalStrings.current
    val theme = LocalGlassTheme.current
    Box(
        modifier = Modifier.fillMaxSize().statusBarsPadding().padding(horizontal = 28.dp),
        contentAlignment = Alignment.Center
    ) {
        Column(
            modifier = Modifier.fillMaxWidth(),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center
        ) {
            Text(
                text = strings.appName,
                color = Color(theme.textPrimary),
                fontSize = 32.sp,
                fontWeight = FontWeight.Bold
            )
            Spacer(Modifier.height(8.dp))
            Text(
                text = strings.tagline,
                color = Color(theme.textSecondary),
                fontSize = 13.sp,
                textAlign = TextAlign.Center
            )
            Spacer(Modifier.height(36.dp))
            LiquidGlassInput(
                value = nickname,
                onValueChange = onNicknameChange,
                placeholder = strings.loginHint,
                onDone = { if (nickname.isNotBlank()) onSubmit() }
            )
            Spacer(Modifier.height(18.dp))
            PrimaryLiquidButton(
                text = strings.loginButton,
                onClick = onSubmit,
                enabled = nickname.isNotBlank()
            )
        }
    }
}

/** 本地初始化（建库/载设置/校验 Key 格式）；进度条仅为占位，真实初始化在 M6 接入。 */
@Composable
fun AuthenticatingScreen(onFinished: () -> Unit) {
    val strings = LocalStrings.current
    LaunchedEffect(Unit) {
        delay(1400)
        onFinished()
    }
    Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
        Text(text = strings.loginLoading, color = Color.White.copy(alpha = 0.8f), fontSize = 14.sp)
    }
}
