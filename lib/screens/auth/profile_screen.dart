import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

/// User profile screen accessible from the daily review page.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
          // Avatar + nickname
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  backgroundImage: (user?.avatarUrl.isNotEmpty ?? false)
                      ? NetworkImage(user!.avatarUrl)
                      : null,
                  child: (user?.avatarUrl.isEmpty ?? true)
                      ? Icon(Icons.person, size: 48, color: theme.colorScheme.primary)
                      : null,
                ),
                const SizedBox(height: 12),
                Text(
                  user?.nickname ?? '未登录',
                  style: theme.textTheme.titleLarge,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Info section
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.tag),
                  title: const Text('微信 OpenID'),
                  subtitle: Text(user?.wechatOpenId ?? '-'),
                ),
                if (user?.wechatUnionId != null) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.fingerprint),
                    title: const Text('UnionID'),
                    subtitle: Text(user!.wechatUnionId!),
                  ),
                ],
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('首次登录'),
                  subtitle: Text(user?.createdAt.isNotEmpty ?? false
                      ? user!.createdAt
                      : '-'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Sync card (placeholder for future)
          Card(
            child: ListTile(
              leading: const Icon(Icons.cloud_sync),
              title: const Text('数据同步'),
              subtitle: const Text('即将推出'),
              trailing: const Icon(Icons.chevron_right),
              enabled: false,
            ),
          ),
          const SizedBox(height: 32),

          // Logout button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _handleLogout(context),
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('退出登录', style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
              ),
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
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('退出', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await context.read<AuthProvider>().logout();
    }
  }
}
