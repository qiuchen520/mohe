package com.mohe.demo

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.core.view.WindowCompat
import com.mohe.liquidui.config.DegradeTier
import com.mohe.shell.MoheRoot

/**
 * 墨盒 UI 演示壳（独立 applicationId，不碰上游 app 模块）。
 * 只负责挂载 MoheRoot；状态机在 :shell。
 */
class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        WindowCompat.setDecorFitsSystemWindows(window, false)
        setContent {
            MoheRoot(tier = DegradeTier.HIGH)
        }
    }
}
