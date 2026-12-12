import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// 世界书条目：命中关键词时把内容注入系统提示。
class WorldBookEntry {
  const WorldBookEntry({required this.keys, required this.content});

  final List<String> keys;
  final String content;

  bool matches(String text) {
    if (keys.isEmpty) return false;
    final lower = text.toLowerCase();
    return keys.any((k) => k.isNotEmpty && lower.contains(k.toLowerCase()));
  }

  Map<String, dynamic> toJson() => {'keys': keys, 'content': content};

  static WorldBookEntry fromJson(Map<String, dynamic> json) => WorldBookEntry(
        keys: ((json['keys'] as List<dynamic>?) ?? const [])
            .map((e) => e.toString())
            .where((e) => e.trim().isNotEmpty)
            .toList(),
        content: json['content'] as String? ?? '',
      );
}

/// 角色：名字 / 头像 emoji / 人设 / 开场白 / 世界书。
class Character {
  const Character({
    required this.id,
    required this.name,
    required this.emoji,
    required this.prompt,
    this.greeting = '',
    this.worldBook = const [],
  });

  final String id;
  final String name;
  final String emoji;
  final String prompt;
  final String greeting;
  final List<WorldBookEntry> worldBook;

  Character copyWith({
    String? name,
    String? emoji,
    String? prompt,
    String? greeting,
    List<WorldBookEntry>? worldBook,
  }) {
    return Character(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      prompt: prompt ?? this.prompt,
      greeting: greeting ?? this.greeting,
      worldBook: worldBook ?? this.worldBook,
    );
  }

  /// 组装最终系统提示：人设 + 命中的世界书条目。
  String systemPromptFor(String recentText) {
    final hits = worldBook.where((e) => e.matches(recentText)).toList();
    if (hits.isEmpty) return prompt;
    final buffer = StringBuffer(prompt)
      ..writeln()
      ..writeln()
      ..writeln('[以下是与当前对话相关的设定资料，请作为背景参考]');
    for (final entry in hits) {
      buffer.writeln(entry.content.trim());
    }
    return buffer.toString();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'prompt': prompt,
        'greeting': greeting,
        'worldBook': worldBook.map((e) => e.toJson()).toList(),
      };

  static Character fromJson(Map<String, dynamic> json) => Character(
        id: json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: json['name'] as String? ?? '角色',
        emoji: json['emoji'] as String? ?? '🙂',
        prompt: json['prompt'] as String? ?? '',
        greeting: json['greeting'] as String? ?? '',
        worldBook: ((json['worldBook'] as List<dynamic>?) ?? [])
            .map((e) => WorldBookEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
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

  static Future<void> upsert(Character character) async {
    final all = await loadAll();
    final index = all.indexWhere((c) => c.id == character.id);
    if (index >= 0) {
      all[index] = character;
    } else {
      all.add(character);
    }
    await saveAll(all);
  }

  static Character create({
    required String name,
    String emoji = '🙂',
    String prompt = '',
    String greeting = '',
    List<WorldBookEntry> worldBook = const [],
  }) {
    return Character(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim().isEmpty ? '新角色' : name.trim(),
      emoji: emoji,
      prompt: prompt.trim().isEmpty ? '你是一个乐于助人的助手。' : prompt.trim(),
      greeting: greeting,
      worldBook: worldBook,
    );
  }
}
