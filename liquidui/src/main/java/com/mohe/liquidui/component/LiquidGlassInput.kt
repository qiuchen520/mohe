package com.mohe.liquidui.component

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.mohe.liquidui.glass.LiquidGlassSurface
import com.mohe.liquidui.theme.LocalGlassTheme
import com.mohe.liquidui.theme.LocalTokens

/**
 * 药丸玻璃输入框。消费：LocalTokens + LocalGlassTheme。
 */
@Composable
fun LiquidGlassInput(
    value: String,
    onValueChange: (String) -> Unit,
    modifier: Modifier = Modifier,
    placeholder: String = "",
    singleLine: Boolean = true,
    onDone: () -> Unit = {}
) {
    val tokens = LocalTokens.current
    val theme = LocalGlassTheme.current
    LiquidGlassSurface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(tokens.radiusPillDp.dp)
    ) {
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(tokens.composerHeightDp.dp)
                .padding(horizontal = 18.dp),
            contentAlignment = Alignment.CenterStart
        ) {
            BasicTextField(
                value = value,
                onValueChange = onValueChange,
                singleLine = singleLine,
                textStyle = TextStyle(
                    color = Color(theme.textPrimary),
                    fontSize = 16.sp
                ),
                cursorBrush = SolidColor(Color(tokens.primaryBlue)),
                keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
                keyboardActions = androidx.compose.foundation.text.KeyboardActions(
                    onDone = { onDone() }
                ),
                modifier = Modifier.fillMaxWidth(),
                decorationBox = { innerTextField ->
                    if (value.isEmpty()) {
                        androidx.compose.material3.Text(
                            text = placeholder,
                            color = Color(theme.textSecondary),
                            fontSize = 16.sp
                        )
                    }
                    innerTextField()
                }
            )
        }
    }
}
