import 'navigation.dart';

class MenuItemSpec {
  const MenuItemSpec(this.labelKey, this.route);
  final String labelKey;
  final MoheRoute route;
}

class MenuPageSpec {
  const MenuPageSpec(this.titleKey, this.items);
  final String titleKey;
  final List<MenuItemSpec> items;
}

/// 加一页只改这里；面板与页签自动跟随。
const List<MenuPageSpec> menuPages = [
  MenuPageSpec('menu_page_chats', [
    MenuItemSpec('menu_rooms', MoheRoute.home),
    MenuItemSpec('menu_assistants', MoheRoute.home),
  ]),
  MenuPageSpec('menu_page_model', [
    MenuItemSpec('menu_providers', MoheRoute.modelConfig),
  ]),
  MenuPageSpec('menu_page_data', [
    MenuItemSpec('menu_memory', MoheRoute.memoryConfig),
    MenuItemSpec('menu_export', MoheRoute.exportPage),
  ]),
  MenuPageSpec('menu_page_system', [
    MenuItemSpec('menu_settings', MoheRoute.settings),
    MenuItemSpec('menu_perf', MoheRoute.perfPanel),
  ]),
];
