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
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;

    return MaterialApp(
      title: strings.appName,
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(dark),
      home: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF070B14), Color(0xFF12203A), Color(0xFF070B14)],
            ),
          ),
          child: Stack(
            children: [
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
              if (_menuOpen && _phase == AppPhase.ready)
                Positioned(
                  top: 72,
                  left: 16,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 280, maxHeight: 440),
                    child: _MenuPanel(onClose: () => setState(() => _menuOpen = false)),
                  ),
                ),
            ],
          ),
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

  ThemeData _buildTheme(bool dark) {
    return ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: ColorScheme.fromSeed(
        seedColor: tokens.primaryBlue,
        brightness: dark ? Brightness.dark : Brightness.light,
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final textColor = dark ? tokens.textPrimaryDark : tokens.textPrimaryLight;
    final secondary = dark ? tokens.textSecondaryDark : tokens.textSecondaryLight;

    return GlassSurface(
      radius: tokens.radiusLg,
      padding: const EdgeInsets.all(10),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
              child: Text(
                strings.appName,
                style: TextStyle(color: textColor, fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
            for (final page in menuPages) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 2),
                child: Text(
                  strings.resolve(page.titleKey),
                  style: TextStyle(color: secondary, fontSize: 11),
                ),
              ),
              for (final item in page.items)
                InkWell(
                  borderRadius: BorderRadius.circular(tokens.radiusSm),
                  onTap: onClose,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                    child: Text(
                      strings.resolve(item.labelKey),
                      style: TextStyle(color: textColor, fontSize: 14),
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
