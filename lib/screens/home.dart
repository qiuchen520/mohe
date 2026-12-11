import 'package:flutter/material.dart';

import '../config/app_strings.dart';
import '../config/tokens.dart';
import '../ui/brand_logo.dart';
import '../ui/icon_action.dart';
import 'chat_screen.dart';
import 'settings_screen.dart';

/// 主页：中间品牌 + 底部三个圆形图标入口（不再用全宽按钮）。
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.nickname});

  final String nickname;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: tokens.maxContentWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 84, 28, 40),
            child: Column(
              children: [
                const Spacer(flex: 3),
                const BrandLogo(size: 92),
                const SizedBox(height: 18),
                Text(
                  strings.appName,
                  style: TextStyle(
                    fontFamily: tokens.handFont,
                    color: tokens.textPrimaryLight,
                    fontSize: 44,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  nickname.isEmpty ? strings.tagline : nickname,
                  style: TextStyle(color: tokens.textSecondaryLight, fontSize: 12),
                ),
                const Spacer(flex: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    GlassIconAction(
                      icon: Icons.add_comment_rounded,
                      label: strings.homeNewChat,
                      primary: true,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const ChatScreen()),
                      ),
                    ),
                    GlassIconAction(
                      icon: Icons.folder_open_rounded,
                      label: strings.homeRooms,
                      onTap: () {},
                    ),
                    GlassIconAction(
                      icon: Icons.tune_rounded,
                      label: strings.homeSettings,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SettingsScreen()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
