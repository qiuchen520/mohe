import 'package:flutter/material.dart';

import '../config/tokens.dart';
import '../data/character_store.dart';
import '../data/chat_api.dart';
import '../data/chat_store.dart';
import '../data/settings_store.dart';
import 'character_edit_screen.dart';
import '../ui/glass.dart';

/// TG 式聊天页：多角色、气泡带头像与时间、流式输出、本地持久化。
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, this.conversationId});

  final String? conversationId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();

  AppSettings _settings = const AppSettings();
  Character? _character;
  Conversation? _conv;
  bool _loading = true;
  bool _sending = false;
  String _live = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final settings = await SettingsStore.load();
    final all = await ChatStore.loadAll();
    final characters = await CharacterStore.loadAll();

    Conversation? existing;
    for (final c in all) {
      if (c.id == widget.conversationId) existing = c;
    }

    final character = existing == null
        ? (characters.isEmpty ? null : characters.first)
        : characters.where((c) => c.id == existing!.characterId).cast<Character?>().firstWhere(
              (c) => c != null,
              orElse: () => characters.isEmpty ? null : characters.first,
            );

    var conv = existing;
    if (conv == null) {
      conv = ChatStore.create(
        characterId: character?.id ?? '',
        title: character?.name ?? '新对话',
      );
      all.add(conv);
      await ChatStore.saveAll(all);
    }

    // 有开场白且会话为空时，先把开场白落到消息里
    if (conv.messages.isEmpty && (character?.greeting.isNotEmpty ?? false)) {
      conv.messages.add(StoredMessage('assistant', character!.greeting));
      await _persist(conv);
    }

    if (!mounted) return;
    setState(() {
      _settings = settings;
      _character = character;
      _conv = conv;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _persist(Conversation conv) async {
    final all = await ChatStore.loadAll();
    final index = all.indexWhere((c) => c.id == conv.id);
    if (index >= 0) {
      all[index] = conv;
    } else {
      all.add(conv);
    }
    await ChatStore.saveAll(all);
  }

  AppSettings get _effectiveSettings {
    final char = _character;
    if (char == null || char.prompt.trim().isEmpty) return _settings;
    final conv = _conv;
    final recent = conv == null
        ? ''
        : conv.messages.reversed.take(6).map((m) => m.content).join('\n');
    return _settings.copyWith(systemPrompt: char.systemPromptFor(recent));
  }

  Future<void> _editCharacter() async {
    final char = _character;
    if (char == null) return;
    final updated = await Navigator.of(context).push<Character>(
      MaterialPageRoute(builder: (_) => CharacterEditScreen(character: char)),
    );
    if (updated == null || !mounted) return;
    setState(() => _character = updated);
  }

  Future<void> _send() async {
    final conv = _conv;
    final text = _input.text.trim();
    if (conv == null || text.isEmpty || _sending) return;

    setState(() {
      conv.messages.add(StoredMessage('user', text));
      if (conv.title == '新对话') {
        conv.title = text.length > 16 ? '${text.substring(0, 16)}…' : text;
      }
      conv.updatedAt = DateTime.now();
      _input.clear();
      _sending = true;
      _live = '';
      _error = null;
    });
    _scrollToBottom();
    await _persist(conv);

    try {
      final api = ChatApi(_effectiveSettings);
      await for (final chunk in api.streamComplete(conv.turns)) {
        if (!mounted) break;
        setState(() => _live += chunk);
        _scrollToBottom();
      }
      if (!mounted) return;
      setState(() {
        if (_live.isNotEmpty) {
          conv.messages.add(StoredMessage('assistant', _live));
          conv.updatedAt = DateTime.now();
        }
        _live = '';
        _sending = false;
      });
      await _persist(conv);
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _sending = false;
        _live = '';
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent + 220,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: tokens.bgMid,
      body: SafeArea(
        child: _loading || _conv == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  _header(),
                  Expanded(child: _messageList(_conv!)),
                  if (_error != null) _errorBar(),
                  _composer(),
                ],
              ),
      ),
    );
  }

  Widget _avatar(double size, {bool tappable = false}) {
    final content = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tokens.primaryBlue.withValues(alpha: 0.20),
            tokens.primaryBlue.withValues(alpha: 0.06),
          ],
        ),
      ),
      child: Text(_character?.emoji ?? '🙂', style: TextStyle(fontSize: size * 0.45)),
    );
    if (!tappable) return content;
    return GestureDetector(onTap: _editCharacter, child: content);
  }

  Widget _header() {
    final conv = _conv!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(Icons.arrow_back_rounded, color: tokens.textPrimaryLight),
            tooltip: '返回',
          ),
          _avatar(36, tappable: true),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _character?.name ?? conv.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: tokens.textPrimaryLight,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _settings.isReady ? '${_settings.model} · 在线' : '未配置模型',
                  style: TextStyle(color: tokens.textSecondaryLight, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _messageList(Conversation conv) {
    final items = conv.messages;
    if (items.isEmpty && _live.isEmpty) {
      return Center(
        child: Text(
          _settings.isReady ? '发条消息开始吧' : '先去设置里填 Base URL 和 API Key',
          style: TextStyle(color: tokens.textSecondaryLight, fontSize: 13),
        ),
      );
    }
    final count = items.length + (_sending || _live.isNotEmpty ? 1 : 0);
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      itemCount: count,
      itemBuilder: (context, i) {
        if (i < items.length) {
          return _bubble(items[i].role == 'user', items[i].content);
        }
        return _bubble(false, _live.isEmpty ? '…' : _live);
      },
    );
  }

  Widget _bubble(bool mine, String text) {
    final maxWidth = MediaQuery.of(context).size.width * 0.74;
    final bubble = Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: const EdgeInsets.fromLTRB(13, 9, 13, 7),
      decoration: BoxDecoration(
        color: mine ? tokens.primaryBlue : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(mine ? 18 : 4),
          bottomRight: Radius.circular(mine ? 4 : 18),
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x12000000), blurRadius: 10, offset: Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: TextStyle(
              color: mine ? Colors.white : tokens.textPrimaryLight,
              fontSize: 14.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            _now(),
            style: TextStyle(
              color: mine ? Colors.white.withValues(alpha: 0.7) : tokens.textSecondaryLight,
              fontSize: 9.5,
            ),
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          // 头像底部与气泡底部对齐，尖角正好贴着头像
          if (!mine) ...[_avatar(30), const SizedBox(width: 6)],
          bubble,
        ],
      ),
    );
  }

  String _now() {
    final t = DateTime.now();
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Widget _errorBar() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEFEF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(_error!, style: const TextStyle(color: Color(0xFFB3261E), fontSize: 12)),
    );
  }

  /// TG 式输入栏：附件 + 输入框 + 表情，输入后右侧变发送键。
  Widget _composer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.attach_file_rounded, color: tokens.textSecondaryLight),
            tooltip: '附件',
          ),
          Expanded(
            child: GlassSurface(
              radius: 22,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      minLines: 1,
                      maxLines: 5,
                      style: TextStyle(color: tokens.textPrimaryLight, fontSize: 15, height: 1.45),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: '发消息…',
                        hintStyle: TextStyle(color: tokens.textSecondaryLight, fontSize: 14),
                      ),
                    ),
                  ),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _input,
                    builder: (context, value, _) {
                      final hasText = value.text.trim().isNotEmpty;
                      return GestureDetector(
                        onTap: hasText ? _send : null,
                        child: Icon(
                          hasText ? Icons.send_rounded : Icons.emoji_emotions_outlined,
                          size: 22,
                          color: hasText ? tokens.primaryBlue : tokens.textSecondaryLight,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _input,
            builder: (context, value, _) {
              final hasText = value.text.trim().isNotEmpty;
              return GestureDetector(
                onTap: hasText ? _send : null,
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: hasText ? tokens.primaryBlue : Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: const [
                      BoxShadow(color: Color(0x1F000000), blurRadius: 12, offset: Offset(0, 6)),
                    ],
                  ),
                  child: _sending
                      ? const Padding(
                          padding: EdgeInsets.all(13),
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Icon(
                          hasText ? Icons.arrow_upward_rounded : Icons.mic_none_rounded,
                          color: hasText ? Colors.white : tokens.textSecondaryLight,
                        ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
