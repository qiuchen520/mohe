import 'package:flutter/material.dart';

import '../config/tokens.dart';
import '../data/chat_api.dart';
import '../data/chat_store.dart';
import '../data/settings_store.dart';
import '../ui/glass.dart';

/// 真实对话页：流式输出 + 会话持久化，Key 只在本地。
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
    Conversation? existing;
    for (final c in all) {
      if (c.id == widget.conversationId) existing = c;
    }
    final conv = existing ?? ChatStore.create();
    if (existing == null) {
      all.add(conv);
      await ChatStore.saveAll(all);
    }
    if (!mounted) return;
    setState(() {
      _settings = settings;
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
      final api = ChatApi(_settings);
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
        _scroll.position.maxScrollExtent + 200,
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
                  _header(_conv!),
                  Expanded(child: _messageList(_conv!)),
                  if (_error != null) _errorBar(),
                  _composer(),
                ],
              ),
      ),
    );
  }

  Widget _header(Conversation conv) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 16, 6),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(Icons.arrow_back_rounded, color: tokens.textPrimaryLight),
            tooltip: '返回',
          ),
          Expanded(
            child: Text(
              conv.title,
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
            _settings.isReady ? _settings.model : '未配置',
            style: TextStyle(color: tokens.textSecondaryLight, fontSize: 11),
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
          _settings.isReady ? '说点什么开始吧' : '先去设置里填 Base URL 和 API Key',
          style: TextStyle(color: tokens.textSecondaryLight, fontSize: 13),
        ),
      );
    }
    final count = items.length + (_sending || _live.isNotEmpty ? 1 : 0);
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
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
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            color: mine ? tokens.primaryBlue : Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 6)),
            ],
          ),
          child: Text(
            text,
            style: TextStyle(
              color: mine ? Colors.white : tokens.textPrimaryLight,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ),
      ),
    );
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

  Widget _composer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: GlassSurface(
              radius: 26,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: TextField(
                controller: _input,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                minLines: 1,
                maxLines: 5,
                style: TextStyle(color: tokens.textPrimaryLight, fontSize: 15, height: 1.45),
                decoration: const InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  hintText: '发消息…',
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _send,
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: _sending ? tokens.primaryBlue.withValues(alpha: 0.5) : tokens.primaryBlue,
                shape: BoxShape.circle,
              ),
              child: _sending
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.arrow_upward_rounded, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
