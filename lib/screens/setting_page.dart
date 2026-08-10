import 'package:flutter/material.dart';
import '../main.dart'; // To access themeNotifier
import '../services/api_service.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  bool _notificationsEnabled = true;
  bool _passcodeLockEnabled = false;

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Language'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('English'),
                trailing: const Icon(Icons.check, color: Colors.green),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('ไทย (Thai)'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('ระบบภาษาไทยกำลังจะตามมาเร็วๆ นี้!')),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Category: Account & Appearance
            _sectionHeader(title: 'App Customization', theme: theme),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  // Dark Mode Switch
                  ListTile(
                    leading: Icon(
                      isDark ? Icons.dark_mode : Icons.light_mode,
                      color: theme.colorScheme.primary,
                    ),
                    title: const Text('Dark Theme'),
                    subtitle: Text(isDark ? 'Enabled' : 'Disabled'),
                    trailing: Switch(
                      value: isDark,
                      onChanged: (value) {
                        themeNotifier.value = value ? ThemeMode.dark : ThemeMode.light;
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  // Notifications Switch
                  ListTile(
                    leading: Icon(
                      _notificationsEnabled
                          ? Icons.notifications_active_outlined
                          : Icons.notifications_off_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    title: const Text('Push Notifications'),
                    subtitle: const Text('Receive warnings & transaction updates'),
                    trailing: Switch(
                      value: _notificationsEnabled,
                      onChanged: (value) {
                        setState(() {
                          _notificationsEnabled = value;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Category: Preferences
            _sectionHeader(title: 'Preferences', theme: theme),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  // Language Selection
                  ListTile(
                    leading: Icon(Icons.language, color: theme.colorScheme.primary),
                    title: const Text('Language'),
                    trailing: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('English'),
                        Icon(Icons.chevron_right, color: Colors.grey),
                      ],
                    ),
                    onTap: _showLanguageDialog,
                  ),
                  const Divider(height: 1),
                  // Security Pin Toggle
                  ListTile(
                    leading: Icon(Icons.security, color: theme.colorScheme.primary),
                    title: const Text('Passcode Lock'),
                    subtitle: const Text('Require PIN on startup'),
                    trailing: Switch(
                      value: _passcodeLockEnabled,
                      onChanged: (value) {
                        setState(() {
                          _passcodeLockEnabled = value;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              value ? 'Passcode Lock enabled!' : 'Passcode Lock disabled.',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Category: Support
            _sectionHeader(title: 'Support & About', theme: theme),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.help_outline, color: theme.colorScheme.primary),
                    title: const Text('Help Center'),
                    trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Help Center is coming soon!')),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.info_outline, color: theme.colorScheme.primary),
                    title: const Text('About Accounting App'),
                    subtitle: const Text('Version 1.0.0'),
                    trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                    onTap: () {
                      showAboutDialog(
                        context: context,
                        applicationName: 'Accounting App',
                        applicationVersion: '1.0.0',
                        applicationLegalese: '© 2026 Accounting Team',
                        applicationIcon: Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 48,
                          color: theme.colorScheme.primary,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Log Out Button
            ElevatedButton.icon(
              onPressed: () async {
                final nav = Navigator.of(context);
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) {
                    return const AlertDialog(
                      content: Row(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(width: 24),
                          Text('กำลังออกจากระบบ...'),
                        ],
                      ),
                    );
                  },
                );

                try {
                  await ApiService.logout();
                } catch (_) {}

                if (mounted) {
                  nav.pop(); // Close dialog
                  nav.pushReplacementNamed('/login');
                }
              },
              icon: const Icon(Icons.logout),
              label: const Text('Log Out'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[600],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader({required String title, required ThemeData theme}) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
