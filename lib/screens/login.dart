import 'package:flutter/material.dart';

import '../config/app_strings.dart';
import '../config/tokens.dart';
import '../ui/app_input.dart';
import '../ui/brand_logo.dart';
import '../ui/buttons.dart';

/// 登录：网名 + 主色按钮（无真实账号，仅本地初始化）。
class LoginScreen extends StatelessWidget {
  const LoginScreen({
    super.key,
    required this.controller,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final VoidCallback onSubmit;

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
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandLogo(size: 84),
              const SizedBox(height: 16),
              Text(
                strings.appName,
                style: TextStyle(
                  fontFamily: tokens.handFont,
                  color: textColor,
                  fontSize: 38,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 8),
              Text(strings.tagline, style: TextStyle(color: secondary, fontSize: 13)),
              const SizedBox(height: 36),
              GlassInput(
                controller: controller,
                hint: strings.loginHint,
                onSubmitted: (_) => onSubmit(),
              ),
              const SizedBox(height: 18),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) => PrimaryButton(
                  text: strings.loginButton,
                  enabled: value.text.trim().isNotEmpty,
                  onTap: onSubmit,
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
