/// 全部动画时长的唯一来源。
class AnimationTokens {
  const AnimationTokens();

  Duration get splashFade => const Duration(milliseconds: 600);
  Duration get splashHold => const Duration(milliseconds: 700);
  Duration get logoOut => const Duration(milliseconds: 400);
  Duration get inputFade => const Duration(milliseconds: 250);
  Duration get orbMorph => const Duration(milliseconds: 320);
  Duration get barsMorph => const Duration(milliseconds: 240);
  Duration get hamburgerFlight => const Duration(milliseconds: 520);
  Duration get panelExpand => const Duration(milliseconds: 320);
  Duration get pillMove => const Duration(milliseconds: 260);
  Duration get pressIn => const Duration(milliseconds: 90);
  Duration get pressOut => const Duration(milliseconds: 160);
}

const AnimationTokens anim = AnimationTokens();
