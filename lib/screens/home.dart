import 'package:flutter/material.dart';

import '../config/app_strings.dart';
import '../config/tokens.dart';
import '../ui/glass.dart';

class RoomItem {
  const RoomItem(this.title, this.subtitle);
  final String title;
  final String subtitle;
}

/// 占位房间数据（M3 接本地存储）。
const List<RoomItem> sampleRooms = [
  RoomItem('写作', '长文与改稿'),
  RoomItem('代码', '工程讨论'),
  RoomItem('日常', '随手记'),
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.nickname});

  final String nickname;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final textColor = dark ? tokens.textPrimaryDark : tokens.textPrimaryLight;
    final secondary = dark ? tokens.textSecondaryDark : tokens.textSecondaryLight;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: tokens.maxContentWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 76, 16, 0),
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.homeTitle,
              style: TextStyle(color: textColor, fontSize: 26, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              nickname.isEmpty ? strings.tagline : '$nickname · ${strings.tagline}',
              style: TextStyle(color: secondary, fontSize: 12),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: sampleRooms.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final room = sampleRooms[index];
                  return GlassSurface(
                    radius: tokens.radiusMd,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          room.title,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(room.subtitle, style: TextStyle(color: secondary, fontSize: 12)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
            ),
          ),
        ),
      ),
    );
  }
}
