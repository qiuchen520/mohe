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

  /// 流式：返回增量文本流。服务端不支持流式时会退化为一次性返回。
  Stream<String> streamComplete(List<ChatTurn> turns) async* {
    if (!settings.isReady) {
      throw ChatApiException('还没配置 API：去设置里填 Base URL 和 Key');
    }
    final body = jsonEncode({
      'model': settings.model,
      'temperature': settings.temperature,
      'stream': true,
      'messages': [
        {'role': 'system', 'content': settings.systemPrompt},
        ...turns.map((t) => t.toJson()),
      ],
    });

    final request = http.Request('POST', _endpoint)
      ..headers.addAll({
        'Content-Type': 'application/json',
        'Accept': 'text/event-stream',
        'Authorization': 'Bearer ${settings.apiKey}',
      })
      ..body = body;

    late final http.StreamedResponse response;
    try {
      response = await http.Client().send(request).timeout(const Duration(seconds: 120));
    } catch (e) {
      throw ChatApiException('网络请求失败：$e');
    }

    if (response.statusCode != 200) {
      final text = await response.stream.bytesToString();
      throw ChatApiException('接口返回 ${response.statusCode}：${_short(text)}');
    }

    final buffer = StringBuffer();
    await for (final chunk in response.stream.transform(utf8.decoder)) {
      buffer.write(chunk);
      var text = buffer.toString();
      var newlineIndex = text.indexOf('\n');
      while (newlineIndex >= 0) {
        final line = text.substring(0, newlineIndex).trim();
        text = text.substring(newlineIndex + 1);
        newlineIndex = text.indexOf('\n');
        if (!line.startsWith('data:')) continue;
        final payload = line.substring(5).trim();
        if (payload == '[DONE]') return;
        try {
          final json = jsonDecode(payload) as Map<String, dynamic>;
          final delta = (json['choices'] as List<dynamic>?)?.first;
          final content = (delta as Map<String, dynamic>?)?['delta']?['content'];
          if (content is String && content.isNotEmpty) yield content;
        } catch (_) {
          // 非 JSON 心跳包直接忽略
        }
      }
      buffer
        ..clear()
        ..write(text);
    }
  }

  String _short(String text) =>
      text.length > 200 ? '${text.substring(0, 200)}…' : text;
}
