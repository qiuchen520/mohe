package com.mohe.liquidui.config

/**
 * 文案与应用名的唯一来源。
 * 规则：应用名只能作为配置值出现，不得写死进包名、类名、资源键或常量名。
 * 改应用名 → 只改这里（并同步 Android 资源里的 strings，见 README）。
 */
data class AppStrings(
    val appName: String = "墨盒",
    val tagline: String = "本地优先 · 模型自选",
    val loginTitle: String = "开始使用",
    val loginHint: String = "你的网名",
    val loginButton: String = "进入",
    val loginLoading: String = "正在准备…",
    val homeTitle: String = "会话",
    val homeEmptyTitle: String = "还没有会话",
    val homeEmptyAction: String = "新建对话",
    val errorTitle: String = "出错了",
    val errorRetry: String = "重试",
    val errorDetails: String = "查看详情",
    val errorGoConfig: String = "去配置",
    val loadingLabel: String = "加载中…",
    val exportTitle: String = "导出与恢复",
    val exportDescription: String = "导出房间、对话与配置（不含明文 API Key）"
) {
    companion object { val Default = AppStrings() }
}
