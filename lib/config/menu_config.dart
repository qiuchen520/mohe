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

/// 只保留主页需要的几个入口；加项只改这里。
const List<MenuPageSpec> menuPages = [
  MenuPageSpec('menu_page_main', [
    MenuItemSpec('menu_rooms', MoheRoute.home),
    MenuItemSpec('menu_providers', MoheRoute.modelConfig),
    MenuItemSpec('menu_export', MoheRoute.exportPage),
    MenuItemSpec('menu_settings', MoheRoute.settings),
  ]),
];
