import 'package:flutter/material.dart';

import '../config/app_strings.dart';
import '../config/tokens.dart';
import '../data/chat_store.dart';
import '../ui/brand_logo.dart';
import '../ui/glass.dart';
import '../ui/icon_action.dart';
import 'chat_screen.dart';
import 'settings_screen.dart';

/// 主页：品牌 + 图标入口 + 最近会话（点进去继续聊）。
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.nickname});

  final String nickname;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Conversation> _conversations = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final list = await ChatStore.loadAll();
    if (!mounted) return;
    setState(() {
      _conversations = list;
      _loading = false;
    });
  }

  Future<void> _openChat({String? id}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ChatScreen(conversationId: id)),
    );
    _reload();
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
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 84, 24, 16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const BrandLogo(size: 76),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.appName,
                          style: TextStyle(
                            fontFamily: tokens.handFont,
                            color: tokens.textPrimaryLight,
                            fontSize: 40,
                            letterSpacing: 3,
                          ),
                        ),
                        Text(
                          widget.nickname.isEmpty ? strings.tagline : widget.nickname,
                          style: TextStyle(color: tokens.textSecondaryLight, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    GlassIconAction(
                      icon: Icons.add_comment_rounded,
                      label: strings.homeNewChat,
                      primary: true,
                      onTap: () => _openChat(),
                    ),
                    GlassIconAction(
                      icon: Icons.forum_rounded,
                      label: strings.homeRooms,
                      onTap: () => _openChat(
                        id: _conversations.isEmpty ? null : _conversations.first.id,
                      ),
                    ),
                    GlassIconAction(
                      icon: Icons.tune_rounded,
                      label: strings.homeSettings,
                      onTap: _openSettings,
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                Expanded(child: _recentList()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _recentList() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_conversations.isEmpty) {
      return Center(
        child: Text(
          strings.homeEmptyTitle,
          style: TextStyle(color: tokens.textSecondaryLight, fontSize: 12),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 12),
      itemCount: _conversations.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final c = _conversations[i];
        final last = c.messages.isEmpty ? '空会话' : c.messages.last.content;
        return GestureDetector(
          onTap: () => _openChat(id: c.id),
          child: GlassSurface(
            radius: tokens.radiusMd,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: tokens.textPrimaryLight,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  last,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: tokens.textSecondaryLight, fontSize: 12),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
