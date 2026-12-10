package com.mohe.liquidui.config

/**
 * 输入区功能面板的唯一声明。
 * 加一个分类（表情/模型/工具）→ 只在这里加一项，面板自动多一页。
 */
enum class ComposerItemAction { EMOTICON, MODEL_PICKER, ATTACH_FILE, TOOL_PICKER, TRANSLATE, MEMORY_TOGGLE }

data class ComposerItemSpec(
    val key: String,
    val labelKey: String,
    val iconKey: String,
    val action: ComposerItemAction
)

data class ComposerPanelPageSpec(
    val key: String,
    val titleKey: String,
    val items: List<ComposerItemSpec>
)

object ComposerPanelConfig {
    val pages: List<ComposerPanelPageSpec> = listOf(
        ComposerPanelPageSpec(
            key = "emoji",
            titleKey = "composer_page_emoji",
            items = listOf(
                ComposerItemSpec("emoji", "composer_emoji", "ic_emoji", ComposerItemAction.EMOTICON)
            )
        ),
        ComposerPanelPageSpec(
            key = "model",
            titleKey = "composer_page_model",
            items = listOf(
                ComposerItemSpec("model", "composer_model", "ic_model", ComposerItemAction.MODEL_PICKER)
            )
        ),
        ComposerPanelPageSpec(
            key = "tools",
            titleKey = "composer_page_tools",
            items = listOf(
                ComposerItemSpec("attach", "composer_attach", "ic_attach", ComposerItemAction.ATTACH_FILE),
                ComposerItemSpec("tools", "composer_tools", "ic_tool", ComposerItemAction.TOOL_PICKER),
                ComposerItemSpec("translate", "composer_translate", "ic_translate", ComposerItemAction.TRANSLATE),
                ComposerItemSpec("memory", "composer_memory", "ic_memory", ComposerItemAction.MEMORY_TOGGLE)
            )
        )
    )
}
