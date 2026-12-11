import 'package:flutter/material.dart';

import '../config/tokens.dart';
import '../data/settings_store.dart';
import '../ui/buttons.dart';
import '../ui/glass.dart';

/// 设置：模型接口配置（本地保存）。
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _baseUrl = TextEditingController();
  final _apiKey = TextEditingController();
  final _model = TextEditingController();
  final _prompt = TextEditingController();
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await SettingsStore.load();
    _baseUrl.text = s.baseUrl;
    _apiKey.text = s.apiKey;
    _model.text = s.model;
    _prompt.text = s.systemPrompt;
    if (mounted) setState(() => _loaded = true);
  }

  @override
  void dispose() {
    _baseUrl.dispose();
    _apiKey.dispose();
    _model.dispose();
    _prompt.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await SettingsStore.save(AppSettings(
      baseUrl: _baseUrl.text,
      apiKey: _apiKey.text,
      model: _model.text,
      systemPrompt: _prompt.text,
    ));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已保存到本地')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: tokens.bgMid,
      body: SafeArea(
        child: !_loaded
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: Icon(Icons.arrow_back_rounded, color: tokens.textPrimaryLight),
                      ),
                      Text('设置',
                          style: TextStyle(
                              color: tokens.textPrimaryLight,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _field('Base URL', _baseUrl, 'https://api.openai.com/v1'),
                  _field('API Key', _apiKey, 'sk-…', obscure: true),
                  _field('模型', _model, 'gpt-4o-mini'),
                  _field('系统提示词', _prompt, '你是一个乐于助人的助手。', lines: 3),
                  const SizedBox(height: 10),
                  PrimaryButton(text: '保存', onTap: _save),
                  const SizedBox(height: 14),
                  Text(
                    'Key 只保存在本机，不经过任何服务器。网页版受浏览器跨域限制，若请求失败请改用 APK 或自建代理。',
                    style: TextStyle(color: tokens.textSecondaryLight, fontSize: 11, height: 1.5),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _field(String label, TextEditingController c, String hint,
      {bool obscure = false, int lines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: tokens.textSecondaryLight, fontSize: 11)),
          const SizedBox(height: 6),
          GlassSurface(
            radius: tokens.radiusMd,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: TextField(
              controller: c,
              obscureText: obscure,
              minLines: lines,
              maxLines: lines,
              style: TextStyle(color: tokens.textPrimaryLight, fontSize: 14),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: TextStyle(color: tokens.textSecondaryLight, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
