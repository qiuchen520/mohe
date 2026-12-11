import 'dart:convert';

import 'package:http/http.dart' as http;

import 'settings_store.dart';

class ChatTurn {
  const ChatTurn(this.role, this.content);
  final String role;
  final String content;

  Map<String, String> toJson() => {'role': role, 'content': content};
}

class ChatApiException implements Exception {
  ChatApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// OpenAI 兼容的 chat/completions 客户端。Key 只在本地使用。
class ChatApi {
  ChatApi(this.settings);

  final AppSettings settings;

  Uri get _endpoint {
    var base = settings.baseUrl.trim();
    while (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }
    return Uri.parse('$base/chat/completions');
  }

  Future<String> complete(List<ChatTurn> turns) async {
    if (!settings.isReady) {
      throw ChatApiException('还没配置 API：去设置里填 Base URL 和 Key');
    }
    final body = jsonEncode({
      'model': settings.model,
      'temperature': settings.temperature,
      'stream': false,
      'messages': [
        {'role': 'system', 'content': settings.systemPrompt},
        ...turns.map((t) => t.toJson()),
      ],
    });

    late final http.Response res;
    try {
      res = await http
          .post(
            _endpoint,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${settings.apiKey}',
            },
            body: body,
          )
          .timeout(const Duration(seconds: 120));
    } catch (e) {
      throw ChatApiException('网络请求失败：$e');
    }

    if (res.statusCode != 200) {
      throw ChatApiException('接口返回 ${res.statusCode}：${_short(res.body)}');
    }

    try {
      final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      final choices = data['choices'] as List<dynamic>?;
      final content = (choices?.first as Map<String, dynamic>?)?['message']?['content'];
      if (content is String && content.isNotEmpty) return content;
      throw ChatApiException('返回里没有内容：${_short(res.body)}');
    } catch (e) {
      throw ChatApiException('解析失败：$e');
    }
  }

  String _short(String text) =>
      text.length > 200 ? '${text.substring(0, 200)}…' : text;
}
