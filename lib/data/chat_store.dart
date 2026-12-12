import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'chat_api.dart';

class StoredMessage {
  const StoredMessage(this.role, this.content);
  final String role;
  final String content;

  Map<String, dynamic> toJson() => {'role': role, 'content': content};

  static StoredMessage fromJson(Map<String, dynamic> json) =>
      StoredMessage(json['role'] as String? ?? 'user', json['content'] as String? ?? '');
}

class Conversation {
  Conversation({
    required this.id,
    required this.title,
    required this.messages,
    required this.updatedAt,
    this.characterId = '',
  });

  final String id;
  String title;
  String characterId;
  final List<StoredMessage> messages;
  DateTime updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'updatedAt': updatedAt.toIso8601String(),
        'characterId': characterId,
        'messages': messages.map((m) => m.toJson()).toList(),
      };

  static Conversation fromJson(Map<String, dynamic> json) => Conversation(
        id: json['id'] as String,
        title: json['title'] as String? ?? '新对话',
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
        characterId: json['characterId'] as String? ?? '',
        messages: ((json['messages'] as List<dynamic>?) ?? [])
            .map((e) => StoredMessage.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  List<ChatTurn> get turns => messages.map((m) => ChatTurn(m.role, m.content)).toList();
}

/// 会话持久化（本地）。刷新/重开都还在。
class ChatStore {
  static const _key = 'conversations_v1';

  static Future<List<Conversation>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final items = list
          .map((e) => Conversation.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return items;
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveAll(List<Conversation> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(list.map((c) => c.toJson()).toList()));
  }

  static Conversation create({String characterId = '', String title = '新对话'}) => Conversation(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        messages: [],
        updatedAt: DateTime.now(),
        characterId: characterId,
      );
}
