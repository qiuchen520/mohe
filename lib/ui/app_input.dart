import 'package:flutter/material.dart';

import '../config/tokens.dart';
import 'glass.dart';

/// 药丸玻璃输入框。
class GlassInput extends StatelessWidget {
  const GlassInput({
    super.key,
    required this.controller,
    required this.hint,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return GlassSurface(
      radius: tokens.radiusPill,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: SizedBox(
        height: 52,
        child: Center(
          child: TextField(
            controller: controller,
            onSubmitted: onSubmitted,
            textInputAction: TextInputAction.done,
            style: TextStyle(
              color: dark ? tokens.textPrimaryDark : tokens.textPrimaryLight,
              fontSize: 16,
            ),
            cursorColor: tokens.primaryBlue,
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              hintText: hint,
              hintStyle: TextStyle(
                color: (dark ? tokens.textSecondaryDark : tokens.textSecondaryLight),
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
