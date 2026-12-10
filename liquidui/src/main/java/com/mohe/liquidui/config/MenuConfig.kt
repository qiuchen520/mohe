package com.mohe.liquidui.config

/**
 * i 字面板的唯一声明：分页、标题、图标、顺序、内容。
 * 加一页 → 只在这里加一项，面板自动多一页、胖胶囊自动可滑到。
 */
data class MenuItemSpec(
    val key: String,
    val labelKey: String,
    val iconKey: String,
    val route: Route
)

data class MenuPageSpec(
    val key: String,
    val titleKey: String,
    val items: List<MenuItemSpec>
)

object MenuConfig {
    val pages: List<MenuPageSpec> = listOf(
        MenuPageSpec(
            key = "chats",
            titleKey = "menu_page_chats",
            items = listOf(
                MenuItemSpec("rooms", "menu_rooms", "ic_rooms", Route.Home),
                MenuItemSpec("assistants", "menu_assistants", "ic_assistant", Route.Home)
            )
        ),
        MenuPageSpec(
            key = "model",
            titleKey = "menu_page_model",
            items = listOf(
                MenuItemSpec("providers", "menu_providers", "ic_key", Route.ModelConfig)
            )
        ),
        MenuPageSpec(
            key = "data",
            titleKey = "menu_page_data",
            items = listOf(
                MenuItemSpec("memory", "menu_memory", "ic_memory", Route.MemoryConfig),
                MenuItemSpec("export", "menu_export", "ic_export", Route.ExportPage)
            )
        ),
        MenuPageSpec(
            key = "system",
            titleKey = "menu_page_system",
            items = listOf(
                MenuItemSpec("settings", "menu_settings", "ic_settings", Route.Settings),
                MenuItemSpec("perf", "menu_perf", "ic_perf", Route.PerfPanel)
            )
        )
    )

    /** 页签数组，胖胶囊只依赖这个。 */
    val tabTitles: List<String> get() = pages.map { it.titleKey }
}
