import 'dart:convert';
import 'dart:typed_data';

import 'character_store.dart';

/// 角色卡导入：支持 SillyTavern / 酒馆的 JSON（v1/v2）与 PNG 内嵌卡片。
class CharacterCardImporter {
  /// 从一段 JSON 文本解析角色卡。
  static Character? fromJsonString(String text, {String emoji = '🎭'}) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is! Map<String, dynamic>) return null;
      return _fromMap(decoded, emoji);
    } catch (_) {
      return null;
    }
  }

  /// 从 PNG 字节里读出内嵌角色卡（tEXt/iTXt 的 chara / ccv3 字段）。
  static Character? fromPngBytes(Uint8List bytes, {String emoji = '🎭'}) {
    try {
      final embedded = _readPngText(bytes, const ['ccv3', 'chara']);
      if (embedded == null) return null;
      final jsonText = utf8.decode(base64Decode(embedded.trim()));
      return fromJsonString(jsonText, emoji: emoji);
    } catch (_) {
      return null;
    }
  }

  static Character? _fromMap(Map<String, dynamic> root, String emoji) {
    final data = root['data'] is Map<String, dynamic>
        ? root['data'] as Map<String, dynamic>
        : root;

    final name = (data['name'] as String?)?.trim();
    if (name == null || name.isEmpty) return null;

    final description = (data['description'] as String?)?.trim() ?? '';
    final personality = (data['personality'] as String?)?.trim() ?? '';
    final scenario = (data['scenario'] as String?)?.trim() ?? '';
    final example = (data['mes_example'] as String?)?.trim() ?? '';
    final firstMes = (data['first_mes'] as String?)?.trim() ?? '';

    final prompt = [
      description.isEmpty ? null : description,
      personality.isEmpty ? null : '性格：$personality',
      scenario.isEmpty ? null : '场景：$scenario',
      example.isEmpty ? null : '对话示例：\n$example',
    ].whereType<String>().join('\n\n');

    final worldBook = <WorldBookEntry>[];
    final book = data['character_book'];
    if (book is Map<String, dynamic> && book['entries'] is List<dynamic>) {
      for (final raw in book['entries'] as List<dynamic>) {
        if (raw is! Map<String, dynamic>) continue;
        final keys = ((raw['keys'] as List<dynamic>?) ?? const [])
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
        final content = (raw['content'] as String?)?.trim() ?? '';
        if (content.isEmpty) continue;
        worldBook.add(WorldBookEntry(keys: keys, content: content));
      }
    }

    return Character(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      emoji: emoji,
      prompt: prompt.isEmpty ? '你是$name。' : prompt,
      greeting: firstMes,
      worldBook: worldBook,
    );
  }

  /// 极简 PNG 解析：只找文本块，不解码图像。
  static String? _readPngText(Uint8List bytes, List<String> keywords) {
    if (bytes.length < 8) return null;
    const signature = [137, 80, 78, 71, 13, 10, 26, 10];
    for (var i = 0; i < signature.length; i++) {
      if (bytes[i] != signature[i]) return null;
    }

    var offset = 8;
    final data = ByteData.sublistView(bytes);
    while (offset + 8 <= bytes.length) {
      final length = data.getUint32(offset);
      final type = String.fromCharCodes(bytes.sublist(offset + 4, offset + 8));
      final chunkStart = offset + 8;
      final chunkEnd = chunkStart + length;
      if (chunkEnd > bytes.length) return null;

      if (type == 'tEXt' || type == 'iTXt') {
        final chunk = bytes.sublist(chunkStart, chunkEnd);
        final separator = chunk.indexOf(0);
        if (separator > 0) {
          final keyword = String.fromCharCodes(chunk.sublist(0, separator));
          if (keywords.contains(keyword.toLowerCase())) {
            if (type == 'tEXt') {
              return utf8.decode(chunk.sublist(separator + 1), allowMalformed: true);
            }
            // iTXt: keyword\0 flag(1) method(1) lang\0 trans\0 text
            var cursor = separator + 1 + 2;
            while (cursor < chunk.length && chunk[cursor] != 0) {
              cursor++;
            }
            cursor++;
            while (cursor < chunk.length && chunk[cursor] != 0) {
              cursor++;
            }
            cursor++;
            if (cursor < chunk.length) {
              return utf8.decode(chunk.sublist(cursor), allowMalformed: true);
            }
          }
        }
      }

      offset = chunkEnd + 4; // 跳过 CRC
    }
    return null;
  }
}
