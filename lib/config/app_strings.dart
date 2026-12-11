/// 文案与应用名的唯一来源。应用名只作为配置值出现。
class AppStrings {
  const AppStrings();

  String get appName => '墨盒';
  String get tagline => '本地优先 · 模型自选';
  String get loginHint => '你的网名';
  String get loginButton => '进入';
  String get loginLoading => '正在准备…';
  String get homeTitle => '会话';
  String get homeEmptyTitle => '还没有会话';
  String get homeNewChat => '新对话';
  String get homeRooms => '房间';
  String get homeSettings => '设置';
  String get islandStatusIdle => '就绪';
  String get islandHint => '点一下展开 · 下滑切任务';
  String get islandGenerating => '生成中';
  String get errorTitle => '出错了';
  String get errorRetry => '重试';
  String get exportTitle => '导出与恢复';

  static const Map<String, String> _labels = {
    'menu_page_chats': '会话',
    'menu_rooms': '房间',
    'menu_assistants': '助手',
    'menu_page_model': '模型',
    'menu_providers': '模型与密钥',
    'menu_page_data': '数据',
    'menu_memory': '记忆',
    'menu_export': '导出与恢复',
    'menu_page_system': '系统',
    'menu_settings': '设置',
    'menu_perf': '性能面板',
    'menu_page_main': '常用',
    'home_new_chat': '新对话',
    'home_rooms': '房间',
    'home_settings': '设置',
  };

  /// 配置里的 key → 文案；缺省回退 key（便于发现漏配）。
  String resolve(String key) => _labels[key] ?? key;
}

const AppStrings strings = AppStrings();
