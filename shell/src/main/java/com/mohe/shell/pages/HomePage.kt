package com.mohe.shell.pages

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.mohe.liquidui.glass.LiquidGlassSurface
import com.mohe.liquidui.theme.LocalGlassTheme
import com.mohe.liquidui.theme.LocalStrings
import com.mohe.liquidui.theme.LocalTokens

/** 占位房间数据（M6 换成 Room 数据库）。 */
data class RoomItem(val id: String, val title: String, val subtitle: String)

object SampleRooms {
    val all = listOf(
        RoomItem("r1", "写作", "长文与改稿"),
        RoomItem("r2", "代码", "工程讨论"),
        RoomItem("r3", "日常", "随手记")
    )
}

@Composable
fun HomePage(nickname: String) {
    val strings = LocalStrings.current
    val theme = LocalGlassTheme.current
    val tokens = LocalTokens.current

    Column(
        modifier = Modifier
            .fillMaxSize()
            .statusBarsPadding()
            .padding(horizontal = 16.dp)
            .padding(top = 76.dp)
    ) {
        Text(
            text = strings.homeTitle,
            color = Color(theme.textPrimary),
            fontSize = 26.sp,
            fontWeight = FontWeight.Bold
        )
        Spacer(Modifier.height(4.dp))
        Text(
            text = if (nickname.isBlank()) strings.tagline else "$nickname · ${strings.tagline}",
            color = Color(theme.textSecondary),
            fontSize = 12.sp
        )
        Spacer(Modifier.height(18.dp))
        LazyColumn(
            verticalArrangement = Arrangement.spacedBy(12.dp),
            contentPadding = PaddingValues(bottom = 24.dp)
        ) {
            items(SampleRooms.all) { room ->
                LiquidGlassSurface(
                    modifier = Modifier.fillMaxWidth(),
                    shape = RoundedCornerShape(tokens.radiusMdDp.dp),
                    contentPadding = 18.dp
                ) {
                    Column {
                        Text(
                            text = room.title,
                            color = Color(theme.textPrimary),
                            fontSize = 17.sp,
                            fontWeight = FontWeight.SemiBold
                        )
                        Spacer(Modifier.height(4.dp))
                        Text(text = room.subtitle, color = Color(theme.textSecondary), fontSize = 12.sp)
                    }
                }
            }
        }
    }
}
