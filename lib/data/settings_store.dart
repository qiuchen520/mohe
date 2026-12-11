import 'package:shared_preferences/shared_preferences.dart';

/// 用户配置：OpenAI 兼容接口地址 / Key / 模型。
class AppSettings {
  const AppSettings({
    this.baseUrl = 'https://api.openai.com/v1',
    this.apiKey = '',
    this.model = 'gpt-4o-mini',
    this.systemPrompt = '你是一个乐于助人的助手。',
    this.temperature = 0.8,
  });

  final String baseUrl;
  final String apiKey;
  final String model;
  final String systemPrompt;
  final double temperature;

  bool get isReady => apiKey.trim().isNotEmpty && baseUrl.trim().isNotEmpty;

  AppSettings copyWith({
    String? baseUrl,
    String? apiKey,
    String? model,
    String? systemPrompt,
    double? temperature,
  }) {
    return AppSettings(
      baseUrl: baseUrl ?? this.baseUrl,
      apiKey: apiKey ?? this.apiKey,
      model: model ?? this.model,
      systemPrompt: systemPrompt ?? this.systemPrompt,
      temperature: temperature ?? this.temperature,
    );
  }
}

/// 配置读写唯一入口（本地存储，不上传）。
class SettingsStore {
  static const _kBaseUrl = 'api_base_url';
  static const _kApiKey = 'api_key';
  static const _kModel = 'api_model';
  static const _kPrompt = 'system_prompt';
  static const _kTemp = 'temperature';

  static Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      baseUrl: prefs.getString(_kBaseUrl) ?? 'https://api.openai.com/v1',
      apiKey: prefs.getString(_kApiKey) ?? '',
      model: prefs.getString(_kModel) ?? 'gpt-4o-mini',
      systemPrompt: prefs.getString(_kPrompt) ?? '你是一个乐于助人的助手。',
      temperature: prefs.getDouble(_kTemp) ?? 0.8,
    );
  }

  static Future<void> save(AppSettings s) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kBaseUrl, s.baseUrl.trim());
    await prefs.setString(_kApiKey, s.apiKey.trim());
    await prefs.setString(_kModel, s.model.trim());
    await prefs.setString(_kPrompt, s.systemPrompt);
    await prefs.setDouble(_kTemp, s.temperature);
  }
}
