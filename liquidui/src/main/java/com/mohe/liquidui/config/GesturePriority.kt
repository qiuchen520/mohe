package com.mohe.liquidui.config

/**
 * 手势仲裁唯一来源。
 *
 * 规则（高 → 低）：
 * 系统返回/侧滑 > 灵动岛热区上下滑 > 页签条长按拖拽 > 面板横向 pager
 * > 面板内部横向滚动 > 页面纵向滚动 > 列表下拉
 *
 * 组件按表注册热区，禁止各自抢手势；冲突场景在实现处注释标注 [GestureOwner]。
 */
enum class GestureOwner {
    SYSTEM_BACK,
    ISLAND_SWIPE,
    TAB_LONG_PRESS,
    PANEL_PAGER,
    INNER_HORIZONTAL_SCROLL,
    PAGE_VERTICAL_SCROLL,
    PULL_REFRESH
}

/** 一个热区的声明；矩形由实现层按布局换算。 */
data class GestureZone(
    val owner: GestureOwner,
    /** 热区描述，便于审查与性能日志 */
    val description: String,
    /** 该热区消费哪些方向的手势 */
    val consumesVertical: Boolean = false,
    val consumesHorizontal: Boolean = false,
    val consumesLongPress: Boolean = false,
    /** 到边界后是否把剩余手势交还给外层 */
    val handsOffAtEdge: Boolean = false
)

object GesturePriority {
    /** 优先级从高到低，与枚举声明顺序一致。 */
    val order: List<GestureOwner> = GestureOwner.entries

    fun priorityOf(owner: GestureOwner): Int = order.indexOf(owner)

    /** a 是否优先于 b。 */
    fun wins(a: GestureOwner, b: GestureOwner): Boolean = priorityOf(a) < priorityOf(b)

    /** 默认热区表：页签条只响应点击/长按，不响应 pager 横滑；灵动岛只在自身热区内拦截纵向。 */
    val zones: List<GestureZone> = listOf(
        GestureZone(GestureOwner.ISLAND_SWIPE, "灵动岛胶囊热区", consumesVertical = true),
        GestureZone(GestureOwner.TAB_LONG_PRESS, "页签条", consumesLongPress = true),
        GestureZone(GestureOwner.PANEL_PAGER, "面板内容区", consumesHorizontal = true),
        GestureZone(
            GestureOwner.INNER_HORIZONTAL_SCROLL, "表情/贴纸横滑",
            consumesHorizontal = true, handsOffAtEdge = true
        ),
        GestureZone(GestureOwner.PAGE_VERTICAL_SCROLL, "页面主体", consumesVertical = true),
        GestureZone(GestureOwner.PULL_REFRESH, "列表下拉", consumesVertical = true)
    )
}
