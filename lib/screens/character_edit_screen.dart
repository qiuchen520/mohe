import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../config/tokens.dart';
import '../data/character_card.dart';
import '../data/character_store.dart';
import '../ui/buttons.dart';
import '../ui/glass.dart';

/// 角色编辑：独立页面（基本资料 / 人设 / 开场白 / 世界书 / 角色卡导入）。
class CharacterEditScreen extends StatefulWidget {
  const CharacterEditScreen({super.key, this.character});

  /// null = 新建角色
  final Character? character;

  @override
  State<CharacterEditScreen> createState() => _CharacterEditScreenState();
}

class _CharacterEditScreenState extends State<CharacterEditScreen> {
  final _name = TextEditingController();
  final _emoji = TextEditingController();
  final _prompt = TextEditingController();
  final _greeting = TextEditingController();

  final List<WorldBookEntryDraft> _worldBook = [];

  @override
  void initState() {
    super.initState();
    final c = widget.character;
    _name.text = c?.name ?? '';
    _emoji.text = c?.emoji ?? '🙂';
    _prompt.text = c?.prompt ?? '';
    _greeting.text = c?.greeting ?? '';
    for (final entry in c?.worldBook ?? const <WorldBookEntry>[]) {
      _worldBook.add(WorldBookEntryDraft(
        keys: TextEditingController(text: entry.keys.join(', ')),
        content: TextEditingController(text: entry.content),
      ));
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _emoji.dispose();
    _prompt.dispose();
    _greeting.dispose();
    for (final e in _worldBook) {
      e.keys.dispose();
      e.content.dispose();
    }
    super.dispose();
  }

  Character _collect() {
    final entries = <WorldBookEntry>[];
    for (final draft in _worldBook) {
      final keys = draft.keys.text
          .split(RegExp(r'[,，]'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final content = draft.content.text.trim();
      if (content.isEmpty) continue;
      entries.add(WorldBookEntry(keys: keys, content: content));
    }
    final base = widget.character;
    final name = _name.text.trim().isEmpty ? '新角色' : _name.text.trim();
    return Character(
      id: base?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      emoji: _emoji.text.trim().isEmpty ? '🙂' : _emoji.text.trim(),
      prompt: _prompt.text.trim().isEmpty ? '你是$name。' : _prompt.text.trim(),
      greeting: _greeting.text.trim(),
      worldBook: entries,
    );
  }

  Future<void> _save() async {
    final character = _collect();
    await CharacterStore.upsert(character);
    if (!mounted) return;
    Navigator.of(context).pop(character);
  }

  Future<void> _importPng() async {
    final result = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.image,
    );
    if (result == null || result.files.isEmpty) return;
    final bytes = result.files.first.bytes;
    if (bytes == null) return;
    final character = CharacterCardImporter.fromPngBytes(bytes);
    if (!mounted) return;
    if (character == null) {
      _toast('这张 PNG 里没有找到角色卡数据');
      return;
    }
    _applyImported(character);
    _toast('已导入：${character.name}');
  }

  Future<void> _importJson() async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('粘贴角色卡 JSON'),
        content: TextField(
          controller: controller,
          maxLines: 8,
          decoration: const InputDecoration(hintText: '{"spec":"chara_card_v2","data":{…}}'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('取消')),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('导入'),
          ),
        ],
      ),
    );
    if (text == null || text.trim().isEmpty) return;
    final character = CharacterCardImporter.fromJsonString(text);
    if (!mounted) return;
    if (character == null) {
      _toast('JSON 解析失败，检查格式');
      return;
    }
    _applyImported(character);
    _toast('已导入：${character.name}');
  }

  void _applyImported(Character character) {
    setState(() {
      _name.text = character.name;
      _emoji.text = character.emoji;
      _prompt.text = character.prompt;
      _greeting.text = character.greeting;
      for (final e in _worldBook) {
        e.keys.dispose();
        e.content.dispose();
      }
      _worldBook
        ..clear()
        ..addAll(character.worldBook.map((e) => WorldBookEntryDraft(
              keys: TextEditingController(text: e.keys.join(', ')),
              content: TextEditingController(text: e.content),
            )));
    });
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: tokens.bgMid,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: Icon(Icons.arrow_back_rounded, color: tokens.textPrimaryLight),
                ),
                Text(
                  widget.character == null ? '新建角色' : '编辑角色',
                  style: TextStyle(
                    color: tokens.textPrimaryLight,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                TextButton(onPressed: _save, child: const Text('保存')),
              ],
            ),
            const SizedBox(height: 8),
            _field('名字', _name, '角色名'),
            _field('头像 emoji', _emoji, '🖋'),
            _field('人设（系统提示词）', _prompt, '你是…', lines: 6),
            _field('开场白', _greeting, '第一句话会显示在聊天里', lines: 3),
            const SizedBox(height: 18),
            Row(
              children: [
                Text(
                  '世界书',
                  style: TextStyle(
                    color: tokens.textPrimaryLight,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => setState(() => _worldBook.add(WorldBookEntryDraft())),
                  child: const Text('+ 条目'),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: GlassButton(text: '导入 PNG 角色卡', onTap: _importPng),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GlassButton(text: '粘贴 JSON', onTap: _importJson),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < _worldBook.length; i++) _worldBookCard(i),
          ],
        ),
      ),
    );
  }

  Widget _worldBookCard(int index) {
    final draft = _worldBook[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassSurface(
        radius: tokens.radiusMd,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('条目 ${index + 1}',
                    style: TextStyle(color: tokens.textSecondaryLight, fontSize: 11)),
                const Spacer(),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    setState(() {
                      _worldBook.removeAt(index);
                    });
                  },
                  icon: Icon(Icons.delete_outline_rounded,
                      size: 18, color: tokens.textSecondaryLight),
                ),
              ],
            ),
            _inlineField('触发关键词（逗号分隔）', draft.keys, '咖啡, 店长'),
            _inlineField('注入内容', draft.content, '关于这条设定的详细描述', lines: 3),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController controller, String hint,
      {int lines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: tokens.textSecondaryLight, fontSize: 11)),
          const SizedBox(height: 6),
          GlassSurface(
            radius: tokens.radiusMd,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: TextField(
              controller: controller,
              minLines: lines,
              maxLines: lines,
              style: TextStyle(color: tokens.textPrimaryLight, fontSize: 14, height: 1.45),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: TextStyle(color: tokens.textSecondaryLight, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inlineField(String label, TextEditingController controller, String hint,
      {int lines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: tokens.textSecondaryLight, fontSize: 10.5)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextField(
              controller: controller,
              minLines: lines,
              maxLines: lines,
              style: TextStyle(color: tokens.textPrimaryLight, fontSize: 13),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: TextStyle(color: tokens.textSecondaryLight, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class WorldBookEntryDraft {
  WorldBookEntryDraft({TextEditingController? keys, TextEditingController? content})
      : keys = keys ?? TextEditingController(),
        content = content ?? TextEditingController();

  final TextEditingController keys;
  final TextEditingController content;
}
