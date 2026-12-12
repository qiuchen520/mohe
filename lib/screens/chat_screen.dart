import 'package:flutter/material.dart';

import '../config/app_strings.dart';
import '../config/tokens.dart';
import '../data/chat_api.dart';
import '../data/settings_store.dart';
import '../ui/glass.dart';

/// 真实对话页：OpenAI 兼容接口，Key 只在本地。
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _input = TextEditingController();
  final List<ChatTurn> _turns = [];
  final ScrollController _scroll = ScrollController();
  AppSettings _settings = const AppSettings();
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await SettingsStore.load();
    if (mounted) setState(() => _settings = s);
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() {
      _turns.add(ChatTurn('user', text));
      _input.clear();
      _sending = true;
      _error = null;
    });
    _scrollToBottom();

    try {
      final reply = await ChatApi(_settings).complete(List.of(_turns));
      if (!mounted) return;
      setState(() {
        _turns.add(ChatTurn('assistant', reply));
        _sending = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _sending = false;
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 160,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: tokens.bgMid,
      body: SafeArea(
        child: Column(
          children: [
            _header(),
            Expanded(
              child: _turns.isEmpty
                  ? Center(
                      child: Text(
                        _settings.isReady
                            ? '说点什么开始吧'
                            : '先去设置里填 Base URL 和 API Key',
                        style: TextStyle(color: tokens.textSecondaryLight, fontSize: 13),
                      ),
                    )
                  : ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      itemCount: _turns.length,
                      itemBuilder: (context, i) => _bubble(_turns[i]),
                    ),
            ),
            if (_error != null) _errorBar(),
            _composer(),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 16, 6),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(Icons.arrow_back_rounded, color: tokens.textPrimaryLight),
            tooltip: '返回',
          ),
          Text(
            _settings.model.isEmpty ? strings.appName : _settings.model,
            style: TextStyle(
              color: tokens.textPrimaryLight,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            _settings.isReady ? '已连接' : '未配置',
            style: TextStyle(color: tokens.textSecondaryLight, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _bubble(ChatTurn turn) {
    final mine = turn.role == 'user';
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: mine ? tokens.primaryBlue : Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 6)),
            ],
          ),
          child: Text(
            turn.content,
            style: TextStyle(
              color: mine ? Colors.white : tokens.textPrimaryLight,
              fontSize: 14,
              height: 1.45,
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
      child: Text(
        _error!,
        style: const TextStyle(color: Color(0xFFB3261E), fontSize: 12),
      ),
    );
  }

  Widget _composer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Row(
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
                maxLines: 4,
                style: TextStyle(color: tokens.textPrimaryLight, fontSize: 15, height: 1.4),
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
                      padding: EdgeInsets.all(12),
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
