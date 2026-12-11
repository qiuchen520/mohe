/// 页面与层级集中声明（level 0 根 / 1 二级 / 2 三级）。
enum MoheRoute {
  splash(0),
  login(0),
  home(0),
  chat(0),
  assistantInfo(1),
  assistantEdit(2),
  settings(1),
  modelConfig(2),
  memoryConfig(2),
  exportPage(2),
  perfPanel(2);

  const MoheRoute(this.level);
  final int level;
}
