import 'package:flutter/material.dart';

import '../config/app_strings.dart';
import '../config/tokens.dart';
import '../ui/brand_logo.dart';
import '../ui/buttons.dart';

/// 主页：只放几个入口按钮，不放列表。
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.nickname, this.onOpenMenu});

  final String nickname;
  final VoidCallback? onOpenMenu;

  @override
  Widget build(BuildContext context) {
    final textColor = tokens.textPrimaryLight;
    final secondary = tokens.textSecondaryLight;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: tokens.maxContentWidth),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    const BrandLogo(size: 58),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.appName,
                          style: TextStyle(
                            fontFamily: tokens.handFont,
                            color: textColor,
                            fontSize: 34,
                            letterSpacing: 2,
                          ),
                        ),
                        Text(
                          nickname.isEmpty ? strings.tagline : nickname,
                          style: TextStyle(color: secondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 56),
                SizedBox(
                  width: double.infinity,
                  child: Center(
                    child: PrimaryButton(text: strings.homeNewChat, onTap: () {}),
                  ),
                ),
                const SizedBox(height: 14),
                Center(child: GlassButton(text: strings.homeRooms, onTap: () {})),
                const SizedBox(height: 14),
                Center(child: GlassButton(text: strings.homeSettings, onTap: () {})),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
