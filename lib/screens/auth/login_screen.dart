import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  bool _valid = false;

  @override
  void initState() {
    super.initState();
    _phoneCtrl.addListener(() {
      final valid = _isValidPhone(_phoneCtrl.text.trim());
      if (valid != _valid) setState(() => _valid = valid);
    });
  }

  bool _isValidPhone(String v) => RegExp(r'^1[3-9]\d{9}$').hasMatch(v);

  void _handleLogin() {
    if (!_valid) return;
    context.read<AuthProvider>().loginWithPhone(_phoneCtrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App icon
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(Icons.auto_stories, size: 56, color: theme.colorScheme.primary),
                ),
                const SizedBox(height: 24),
                Text(
                  'Daylog日记',
                  style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  '学习 · 习惯 · 生活记录',
                  style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 48),

                // Phone input
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  maxLength: 11,
                  style: theme.textTheme.titleLarge,
                  decoration: InputDecoration(
                    labelText: '手机号',
                    hintText: '输入手机号登录',
                    prefixIcon: const Icon(Icons.phone_android),
                    counterText: '',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                  ),
                ),
                const SizedBox(height: 20),

                // Login button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _valid ? _handleLogin : null,
                    icon: const Icon(Icons.login),
                    label: const Text('登录', style: TextStyle(fontSize: 16)),
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Guest mode
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () => context.read<AuthProvider>().loginAsGuest(),
                    icon: const Icon(Icons.person_outline),
                    label: const Text('跳过登录，离线使用'),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                Text(
                  '手机号仅用于本地身份标识\n不会上传至任何服务器',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }
}
