import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (xfile != null && mounted) {
      await context.read<AuthProvider>().updateAvatar(xfile.path);
    }
  }

  Future<void> _editNickname() async {
    final auth = context.read<AuthProvider>();
    final ctrl = TextEditingController(text: auth.user?.nickname ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('修改昵称'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 20,
          decoration: const InputDecoration(hintText: '输入新昵称'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('取消')),
          TextButton(onPressed: () => Navigator.pop(c, ctrl.text.trim()), child: const Text('确定')),
        ],
      ),
    );
    if (result != null && result.isNotEmpty && mounted) {
      await auth.updateNickname(result);
    }
  }

  Widget _avatarWidget(AuthProvider auth, ThemeData theme) {
    final user = auth.user;
    final hasAvatar = user?.avatarUrl.isNotEmpty ?? false;

    Widget child;
    if (hasAvatar && File(user!.avatarUrl).existsSync()) {
      child = CircleAvatar(
        radius: 48,
        backgroundColor: theme.colorScheme.primaryContainer,
        backgroundImage: FileImage(File(user.avatarUrl)),
      );
    } else {
      child = CircleAvatar(
        radius: 48,
        backgroundColor: theme.colorScheme.primaryContainer,
        child: Icon(Icons.person, size: 48, color: theme.colorScheme.primary),
      );
    }

    return Stack(
      children: [
        child,
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: _pickAvatar,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('个人中心')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                _avatarWidget(auth, theme),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: _editNickname,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(user?.nickname ?? '未登录', style: theme.textTheme.titleLarge),
                      const SizedBox(width: 4),
                      Icon(Icons.edit, size: 18, color: theme.colorScheme.primary),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.phone_android),
                  title: const Text('手机号'),
                  subtitle: Text(user?.wechatOpenId ?? '-'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('首次登录'),
                  subtitle: Text(user?.createdAt.isNotEmpty ?? false ? user!.createdAt : '-'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _handleLogout(context),
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('退出登录', style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('退出登录'),
        content: const Text('退出后本地数据仍会保留，下次登录可继续使用。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('取消')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('退出', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirmed == true) {
      await context.read<AuthProvider>().logout();
    }
  }
}
