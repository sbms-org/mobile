import 'package:flutter/material.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/sbms.dart';
import '../../core/services/app_info.dart';
import '../../widgets/common.dart';
import '../chat/conversations_page.dart';
import 'edit_profile_page.dart';
import 'notifications_page.dart';
import 'settings_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _switching = false;

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'Your saved drafts stay on this device. You can sign in again at any time.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await AuthScope.of(context, listen: false).logout();
    }
  }

  Future<void> _switchRole(String role) async {
    final auth = AuthScope.of(context, listen: false);
    setState(() => _switching = true);
    final ok = await auth.switchRole(role);
    if (!mounted) return;
    setState(() => _switching = false);
    if (!ok) {
      showAppSnack(context, auth.error ?? 'Could not switch role', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final user = auth.user!;
    final verification = user.activeRole == SbmsRoles.provider
        ? 'Provider profile'
        : 'Account active';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotificationsPage()),
            ),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: auth.refreshMe,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            AppCard(
              child: Row(
                children: [
                  AvatarCircle(
                    name: user.fullName,
                    imageUrl: user.avatarUrl,
                    size: 64,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.fullName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.email ?? user.phone ?? 'No contact on file',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            StatusPill(
                              label: SbmsRoles.label(user.role),
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                verification,
                                style: const TextStyle(
                                  fontSize: 8,
                                  height: 1.2,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const EditProfilePage(),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (user.roles.length > 1) ...[
              const SectionHeading('Switch role'),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    for (final role in user.roles)
                      ListTile(
                        enabled: !_switching,
                        onTap: role == user.role
                            ? null
                            : () => _switchRole(role),
                        leading: Icon(
                          role == user.role
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: role == user.role
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                        title: Text(SbmsRoles.label(role)),
                        subtitle: Text(_roleHint(role)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            const SectionHeading('Account'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _MenuTile(
                    icon: Icons.person_outline,
                    label: 'Edit profile',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const EditProfilePage(),
                      ),
                    ),
                  ),
                  _MenuTile(
                    icon: Icons.chat_bubble_outline,
                    label: 'Messages',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ConversationsPage(),
                      ),
                    ),
                  ),
                  _MenuTile(
                    icon: Icons.notifications_none_rounded,
                    label: 'Notifications',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const NotificationsPage(),
                      ),
                    ),
                  ),
                  _MenuTile(
                    icon: Icons.settings_outlined,
                    label: 'Settings',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsPage()),
                    ),
                  ),
                  _MenuTile(
                    icon: Icons.help_outline,
                    label: 'Help and support',
                    onTap: () => _showHelp(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              padding: EdgeInsets.zero,
              child: _MenuTile(
                icon: Icons.logout,
                label: 'Sign out',
                color: AppColors.error,
                onTap: _signOut,
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: Text(
                AppInfo.displayName,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showHelp(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Help and support',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Open the Support tab to create an issue. Support agents reply inside the issue thread, and urgent safety concerns can be escalated from an active booking.',
                style: TextStyle(fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 10),
              const Text(
                'For account or verification problems, include the relevant booking or provider name so the team can help faster.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _roleHint(String role) {
    switch (role) {
      case SbmsRoles.provider:
        return 'Manage services, bookings and work posts';
      case SbmsRoles.supportAgent:
        return 'Handle client and provider issues';
      case SbmsRoles.administrator:
        return 'Platform configuration and oversight';
      default:
        return 'Book services and manage your activity';
    }
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: color ?? AppColors.primary),
      title: Text(
        label,
        style: TextStyle(
          color: color ?? AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, size: 20),
    );
  }
}
