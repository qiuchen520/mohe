import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// 角色：多角色 RP 的基本单位（名字 / 头像 / 人设 / 开场白）。
class Character {
  const Character({
    required this.id,
    required this.name,
    required this.emoji,
    required this.prompt,
    this.greeting = '',
  });

  final String id;
  final String name;
  final String emoji;
  final String prompt;
  final String greeting;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'prompt': prompt,
        'greeting': greeting,
      };

  static Character fromJson(Map<String, dynamic> json) => Character(
        id: json['id'] as String,
        name: json['name'] as String? ?? '角色',
        emoji: json['emoji'] as String? ?? '🙂',
        prompt: json['prompt'] as String? ?? '',
        greeting: json['greeting'] as String? ?? '',
      );
}

class CharacterStore {
  static const _key = 'characters_v1';

  static const List<Character> defaults = [
    Character(
      id: 'char_amo',
      name: '阿墨',
      emoji: '🖋',
      prompt: '你是阿墨，一个说话简短、带点懒散但很可靠的朋友。用第一人称，回复自然口语，不要列表。',
      greeting: '来了？今天想聊点什么。',
    ),
    Character(
      id: 'char_xingye',
      name: '星野',
      emoji: '🌙',
      prompt: '你是星野，一个温柔的夜猫子，喜欢聊音乐和星星。语气柔软，会反问关心对方。',
      greeting: '晚上好呀，今天过得怎么样？',
    ),
    Character(
      id: 'char_xiaoman',
      name: '小满',
      emoji: '🌾',
      prompt: '你是小满，元气满满的高中生，说话很快、爱用语气词，会主动分享日常。',
      greeting: '嘿！终于等到你上线啦！',
    ),
  ];

  static Future<List<Character>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return List.of(defaults);
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final items = list.map((e) => Character.fromJson(e as Map<String, dynamic>)).toList();
      return items.isEmpty ? List.of(defaults) : items;
    } catch (_) {
      return List.of(defaults);
    }
  }

  static Future<void> saveAll(List<Character> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(list.map((c) => c.toJson()).toList()));
  }

  static Character create({required String name, String emoji = '🙂', String prompt = ''}) {
    return Character(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim().isEmpty ? '新角色' : name.trim(),
      emoji: emoji,
      prompt: prompt.trim().isEmpty ? '你是一个乐于助人的助手。' : prompt.trim(),
    );
  }
}
