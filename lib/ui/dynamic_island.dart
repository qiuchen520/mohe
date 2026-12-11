import 'package:flutter/material.dart';

import '../config/animations.dart';
import '../config/tokens.dart';
import 'brand_logo.dart';
import 'glass.dart';

/// 顶部中央灵动岛：常态显示身份与状态，点击展开/收起。
/// 只在自己热区内拦截手势（见 docs/COMMAND.md 手势仲裁）。
class DynamicIsland extends StatefulWidget {
  const DynamicIsland({
    super.key,
    required this.title,
    required this.status,
    this.expandedHint,
  });

  final String title;
  final String status;
  final String? expandedHint;

  @override
  State<DynamicIsland> createState() => _DynamicIslandState();
}

class _DynamicIslandState extends State<DynamicIsland> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final expanded = _expanded;
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: anim.panelExpand,
        curve: Curves.easeOutCubic,
        width: expanded ? 300 : 158,
        height: expanded ? 96 : 40,
        child: GlassSurface(
          radius: tokens.radiusPill,
          padding: EdgeInsets.symmetric(horizontal: expanded ? 16 : 12, vertical: 8),
          child: expanded ? _expandedContent() : _collapsedContent(),
        ),
      ),
    );
  }

  Widget _collapsedContent() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const BrandLogo(size: 24),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            widget.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: tokens.textPrimaryLight,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        _StatusDot(),
        const SizedBox(width: 5),
        Text(widget.status, style: TextStyle(color: tokens.textSecondaryLight, fontSize: 11)),
      ],
    );
  }

  Widget _expandedContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            const BrandLogo(size: 30),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.title,
                    style: TextStyle(
                      color: tokens.textPrimaryLight,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      _StatusDot(),
                      const SizedBox(width: 6),
                      Text(widget.status,
                          style: TextStyle(color: tokens.textSecondaryLight, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (widget.expandedHint != null) ...[
          const SizedBox(height: 8),
          Text(
            widget.expandedHint!,
            style: TextStyle(color: tokens.textSecondaryLight, fontSize: 11),
          ),
        ],
      ],
    );
  }
}

class _StatusDot extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF30D158)),
    );
  }
}
