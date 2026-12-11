import 'package:flutter/material.dart';

import '../config/app_strings.dart';
import '../config/tokens.dart';
import '../ui/app_input.dart';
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
              Text(
                strings.appName,
                style: TextStyle(
                  color: textColor,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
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

/// 初始化中：只有一行提示，加载球在根节点中央（避免文字压住球）。
class AuthenticatingScreen extends StatelessWidget {
  const AuthenticatingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 96),
        child: Text(
          strings.loginLoading,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
        ),
      ),
    );
  }
}
