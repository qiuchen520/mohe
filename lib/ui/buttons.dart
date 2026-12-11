import 'package:flutter/material.dart';

import '../config/tokens.dart';
import 'glass.dart';

/// 玻璃按钮：按压缩放 + 回弹。
class GlassButton extends StatefulWidget {
  const GlassButton({super.key, required this.text, required this.onTap, this.enabled = true});

  final String text;
  final VoidCallback onTap;
  final bool enabled;

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: widget.text,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.enabled ? widget.onTap : null,
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: GlassSurface(
            radius: tokens.radiusPill,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            child: Text(
              widget.text,
              style: TextStyle(
                color: (dark ? tokens.textPrimaryDark : tokens.textPrimaryLight)
                    .withValues(alpha: widget.enabled ? 1 : 0.5),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 主色实心按钮（登录/发送等唯一主操作）。
class PrimaryButton extends StatefulWidget {
  const PrimaryButton({super.key, required this.text, required this.onTap, this.enabled = true});

  final String text;
  final VoidCallback onTap;
  final bool enabled;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.text,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.enabled ? widget.onTap : null,
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: Container(
            constraints: BoxConstraints(minHeight: tokens.touchTargetMin),
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            decoration: BoxDecoration(
              color: tokens.primaryBlue.withValues(alpha: widget.enabled ? 1 : 0.45),
              borderRadius: BorderRadius.circular(tokens.radiusPill),
              boxShadow: const [
                BoxShadow(color: Color(0x332F80FF), blurRadius: 18, offset: Offset(0, 8)),
              ],
            ),
            child: Text(
              widget.text,
              style: TextStyle(color: tokens.onPrimary, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}
