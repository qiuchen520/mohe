import 'package:flutter/material.dart';

import '../config/tokens.dart';
import 'glass.dart';

/// 圆形玻璃图标按钮：只占图标大小，不会把整行撑宽。
class GlassIconAction extends StatelessWidget {
  const GlassIconAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final size = 60.0;
    final bg = primary ? tokens.primaryBlue : Colors.transparent;
    final fg = primary ? Colors.white : tokens.textPrimaryLight;

    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: primary ? bg : null,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: primary ? const Color(0x332F80FF) : const Color(0x1F000000),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: primary
                  ? Icon(icon, color: fg, size: 24)
                  : GlassSurface(
                      radius: tokens.radiusPill,
                      child: Icon(icon, color: fg, size: 24),
                    ),
            ),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(color: tokens.textSecondaryLight, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
