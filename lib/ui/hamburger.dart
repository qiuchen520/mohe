import 'package:flutter/material.dart';

import '../config/animations.dart';
import '../config/tokens.dart';

/// 三条横线，蓝底白线体系的一部分。
class HamburgerGlyph extends StatelessWidget {
  const HamburgerGlyph({super.key, this.color = Colors.white, this.scale = 1.0});

  final Color color;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return Container(
          margin: EdgeInsets.only(bottom: index == 2 ? 0 : 4 * scale),
          width: 18 * scale,
          height: 2.2 * scale,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}

/// 加载球 ⇄ 汉堡，同一个按钮的 morph 两端。
class MorphHamburger extends StatefulWidget {
  const MorphHamburger({
    super.key,
    required this.loading,
    required this.onTap,
    this.semanticLabel,
  });

  final bool loading;
  final VoidCallback onTap;
  final String? semanticLabel;

  @override
  State<MorphHamburger> createState() => _MorphHamburgerState();
}

class _MorphHamburgerState extends State<MorphHamburger>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = tokens.hamburgerSize;
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: anim.barsMorph,
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: tokens.primaryBlue,
            shape: BoxShape.circle,
            boxShadow: const [
              BoxShadow(color: Color(0x40000000), blurRadius: 18, offset: Offset(0, 8)),
            ],
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: anim.barsMorph,
              child: widget.loading
                  ? RotationTransition(
                      key: const ValueKey('loading'),
                      turns: _spin,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 2,
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: SizedBox(
                            width: 2,
                            height: 6,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(1),
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  : const HamburgerGlyph(key: ValueKey('bars')),
            ),
          ),
        ),
      ),
    );
  }
}
