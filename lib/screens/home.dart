import 'package:flutter/material.dart';

import '../config/app_strings.dart';
import '../config/tokens.dart';
import '../data/character_store.dart';
import '../data/chat_store.dart';
import '../ui/brand_logo.dart';
import '../ui/glass.dart';
import 'character_edit_screen.dart';
import 'chat_screen.dart';
import 'settings_screen.dart';

/// TG 式会话列表：每个会话绑一个角色，左侧头像、右侧最后一条消息与时间。
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.nickname});

  final String nickname;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Conversation> _conversations = [];
  List<Character> _characters = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final convs = await ChatStore.loadAll();
    final chars = await CharacterStore.loadAll();
    if (!mounted) return;
    setState(() {
      _conversations = convs;
      _characters = chars;
      _loading = false;
    });
  }

  Character? _characterOf(Conversation conv) {
    for (final c in _characters) {
      if (c.id == conv.characterId) return c;
    }
    return _characters.isEmpty ? null : _characters.first;
  }

  Future<void> _openChat(String id) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ChatScreen(conversationId: id)),
    );
    _reload();
  }

  Future<void> _newChat() async {
    final character = await showModalBottomSheet<Character>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _CharacterPicker(characters: _characters, onCreate: _createCharacter),
    );
    if (character == null || !mounted) return;
    final conv = ChatStore.create(characterId: character.id, title: character.name);
    final all = await ChatStore.loadAll();
    all.add(conv);
    await ChatStore.saveAll(all);
    if (!mounted) return;
    await _openChat(conv.id);
  }

  Future<Character?> _createCharacter(String name, String prompt) async {
    final character = CharacterStore.create(name: name, prompt: prompt);
    final all = await CharacterStore.loadAll();
    all.add(character);
    await CharacterStore.saveAll(all);
    return character;
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: tokens.maxContentWidth),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            floatingActionButton: FloatingActionButton(
              onPressed: _newChat,
              backgroundColor: tokens.primaryBlue,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add_rounded),
            ),
            body: Column(
              children: [
                _header(),
                Expanded(child: _list()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 14, 10),
      child: Row(
        children: [
          const BrandLogo(size: 34),
          const SizedBox(width: 10),
          Text(
            strings.appName,
            style: TextStyle(
              fontFamily: tokens.handFont,
              color: tokens.textPrimaryLight,
              fontSize: 26,
              letterSpacing: 2,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: _openSettings,
            icon: Icon(Icons.tune_rounded, color: tokens.textSecondaryLight),
            tooltip: '设置',
          ),
        ],
      ),
    );
  }

  Widget _list() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_conversations.isEmpty) {
      return Center(
        child: Text(
          '点右下角 + 选一个角色开始',
          style: TextStyle(color: tokens.textSecondaryLight, fontSize: 13),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 90),
      itemCount: _conversations.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final conv = _conversations[i];
        final character = _characterOf(conv);
        final last = conv.messages.isEmpty ? '（还没有消息）' : conv.messages.last.content;
        return GestureDetector(
          onTap: () => _openChat(conv.id),
          child: GlassSurface(
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                _avatar(character),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              character?.name ?? conv.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: tokens.textPrimaryLight,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            _timeText(conv.updatedAt),
                            style: TextStyle(color: tokens.textSecondaryLight, fontSize: 10.5),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        last,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: tokens.textSecondaryLight, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _avatar(Character? character) {
    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tokens.primaryBlue.withValues(alpha: 0.22),
            tokens.primaryBlue.withValues(alpha: 0.08),
          ],
        ),
      ),
      child: Text(character?.emoji ?? '🙂', style: const TextStyle(fontSize: 21)),
    );
  }

  String _timeText(DateTime t) {
    final now = DateTime.now();
    if (now.difference(t).inDays == 0) {
      final h = t.hour.toString().padLeft(2, '0');
      final m = t.minute.toString().padLeft(2, '0');
      return '$h:$m';
    }
    return '${t.month}/${t.day}';
  }
}

/// 角色选择：从已有角色里选，或当场新建一个。
class _CharacterPicker extends StatelessWidget {
  const _CharacterPicker({required this.characters, required this.onCreate});

  final List<Character> characters;
  final Future<Character?> Function(String name, String prompt) onCreate;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 24),
      child: GlassSurface(
        radius: 24,
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '选择角色',
              style: TextStyle(
                color: tokens.textPrimaryLight,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: characters.length + 1,
                separatorBuilder: (_, __) => const SizedBox(height: 6),
                itemBuilder: (context, i) {
                  if (i == characters.length) {
                    return TextButton(
                      onPressed: () async {
                        final created = await _promptCreate(context);
                        if (created != null && context.mounted) Navigator.pop(context, created);
                      },
                      child: const Text('+ 新建角色'),
                    );
                  }
                  final c = characters[i];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Text(c.emoji, style: const TextStyle(fontSize: 22)),
                    title: Text(c.name, style: TextStyle(color: tokens.textPrimaryLight)),
                    subtitle: Text(
                      c.prompt,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: tokens.textSecondaryLight, fontSize: 11),
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.edit_outlined,
                          size: 18, color: tokens.textSecondaryLight),
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CharacterEditScreen(character: c),
                          ),
                        );
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                    onTap: () => Navigator.pop(context, c),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<Character?> _promptCreate(BuildContext context) async {
    final nameController = TextEditingController();
    final promptController = TextEditingController();
    return showDialog<Character>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('新建角色'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: '名字'),
            ),
            TextField(
              controller: promptController,
              decoration: const InputDecoration(labelText: '人设（系统提示词）'),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('取消')),
          TextButton(
            onPressed: () async {
              final created = await onCreate(nameController.text, promptController.text);
              if (dialogContext.mounted) Navigator.pop(dialogContext, created);
            },
            child: const Text('创建'),
          ),
        ],
      ),
    );
  }
}
