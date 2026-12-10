package com.mohe.liquidui.config

/**
 * 页面与层级关系的唯一声明。
 * 页面内部禁止硬编码跳转目标，统一用 [Route] 常量。
 *
 * level: 0 = 根/首页，1 = 二级页（从菜单进入），2 = 三级页（二级页内按钮进入）
 */
sealed class Route(val key: String, val level: Int) {
    data object Splash : Route("splash", 0)
    data object Login : Route("login", 0)
    data object Home : Route("home", 0)
    data class Chat(val conversationId: String) : Route("chat/$conversationId", 0)
    data class AssistantInfo(val assistantId: String) : Route("assistant/$assistantId", 1)
    data class AssistantEdit(val assistantId: String) : Route("assistant/$assistantId/edit", 2)
    data class MenuPage(val pageKey: String) : Route("menu/$pageKey", 1)
    data object Settings : Route("settings", 1)
    data object ModelConfig : Route("model", 2)
    data object MemoryConfig : Route("memory", 2)
    data object ExportPage : Route("export", 2)
    data object PerfPanel : Route("perf", 2)
}

object NavigationGraph {
    val root: Route = Route.Home

    /** 首页可直达的一级页（由 [MenuConfig] 引用，取各页条目路由去重）。 */
    val menuPages: List<Route>
        get() = MenuConfig.pages.flatMap { page -> page.items.map { it.route } }.distinct()

    fun levelOf(route: Route): Int = route.level

    /** 返回目标：三级页回二级页，二级页回首页。 */
    fun backTarget(route: Route): Route = when (route.level) {
        0 -> Route.Home
        1 -> Route.Home
        else -> Route.Home
    }
}
