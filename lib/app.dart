import 'dart:async';

import 'package:flutter/material.dart';

import 'config/animations.dart';
import 'config/app_strings.dart';
import 'config/degrade.dart';
import 'config/menu_config.dart';
import 'config/tokens.dart';
import 'screens/home.dart';
import 'screens/loading.dart';
import 'screens/login.dart';
import 'screens/splash.dart';
import 'ui/dynamic_island.dart';
import 'ui/glass.dart';
import 'ui/hamburger.dart';

/// 应用阶段（见 docs/COMMAND.md 状态机）。
enum AppPhase { splash, login, authenticating, ready }

class MoheApp extends StatefulWidget {
  const MoheApp({super.key, this.tier = DegradeTier.high});

  final DegradeTier tier;

  @override
  State<MoheApp> createState() => _MoheAppState();
}

class _MoheAppState extends State<MoheApp> {
  AppPhase _phase = AppPhase.splash;
  bool _menuOpen = false;
  String _nickname = '';
  final TextEditingController _controller = TextEditingController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1250), () {
      if (mounted) setState(() => _phase = AppPhase.login);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _startAuth() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _nickname = name;
      _phase = AppPhase.authenticating;
      _menuOpen = false;
    });
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _phase = AppPhase.ready);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: strings.appName,
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      themeMode: ThemeMode.light,
      home: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            const Positioned.fill(child: _BrightBackground()),
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 380),
                child: KeyedSubtree(key: ValueKey(_phase), child: _buildPhase()),
              ),
            ),
            if (_phase == AppPhase.authenticating || _phase == AppPhase.ready)
              Positioned.fill(
                child: AnimatedAlign(
                  alignment: _phase == AppPhase.ready
                      ? Alignment.topLeft
                      : Alignment.center,
                  duration: anim.hamburgerFlight,
                  curve: Curves.easeOutCubic,
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: _phase == AppPhase.ready ? 16 : 0,
                      top: _phase == AppPhase.ready ? 8 : 0,
                    ),
                    child: MorphHamburger(
                      loading: _phase == AppPhase.authenticating,
                      semanticLabel: strings.appName,
                      onTap: () {
                        if (_phase == AppPhase.ready) {
                          setState(() => _menuOpen = !_menuOpen);
                        }
                      },
                    ),
                  ),
                ),
              ),
            if (_phase == AppPhase.ready)
              Positioned(
                top: 10,
                left: 0,
                right: 0,
                child: Center(
                  child: DynamicIsland(
                    title: _nickname.isEmpty ? strings.appName : _nickname,
                    status: strings.islandStatusIdle,
                    expandedHint: strings.islandHint,
                  ),
                ),
              ),
            if (_menuOpen && _phase == AppPhase.ready)
              Positioned(
                top: 72,
                left: 16,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280, maxHeight: 420),
                  child: _MenuPanel(onClose: () => setState(() => _menuOpen = false)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhase() {
    switch (_phase) {
      case AppPhase.splash:
        return const SplashScreen();
      case AppPhase.login:
        return LoginScreen(controller: _controller, onSubmit: _startAuth);
      case AppPhase.authenticating:
        return const LoadingScreen();
      case AppPhase.ready:
        return HomeScreen(nickname: _nickname);
    }
  }

  ThemeData _buildTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: ColorScheme.fromSeed(seedColor: tokens.primaryBlue),
    );
  }
}

/// 明亮白底 + 两团暖光，像被阳光照过的纸。
class _BrightBackground extends StatelessWidget {
  const _BrightBackground();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tokens.bgTop, tokens.bgMid, tokens.bgBottom],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -120,
            right: -80,
            child: _Glow(color: tokens.sunGlow, size: 320),
          ),
          Positioned(
            bottom: -140,
            left: -100,
            child: _Glow(color: tokens.primaryBlue.withValues(alpha: 0.12), size: 360),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: 0.55), color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

/// 占位下拉面板（M2 换成分裂圆球 + i 字面板）。内容由 menuPages 配置驱动。
class _MenuPanel extends StatelessWidget {
  const _MenuPanel({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      radius: tokens.radiusLg,
      padding: const EdgeInsets.all(8),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final page in menuPages) ...[
              for (final item in page.items)
                InkWell(
                  borderRadius: BorderRadius.circular(tokens.radiusSm),
                  onTap: onClose,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    child: Text(
                      strings.resolve(item.labelKey),
                      style: TextStyle(color: tokens.textPrimaryLight, fontSize: 15),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
