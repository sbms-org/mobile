import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/api/sbms_api.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/app_settings.dart';
import '../../main.dart';
import '../../widgets/common.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  Map<String, bool> _prefs = const {};
  bool _loading = true;
  bool _saving = false;
  String? _error;

  static const _fields = <String, String>{
    'push_enabled': 'Push notifications',
    'sms_enabled': 'SMS updates',
    'email_enabled': 'Email updates',
    'booking_updates': 'Booking and check-in updates',
    'marketing': 'Product news',
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await SbmsApi.notificationPreferences();
      setState(() {
        _prefs = {
          for (final entry in _fields.entries)
            entry.key: _flag(data[entry.key]),
        };
      });
    } catch (error) {
      setState(() => _error = describeError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool _flag(dynamic value) {
    if (value is bool) return value;
    return value != null && value.toString() != '0';
  }

  Future<void> _toggle(String key, bool value) async {
    final previous = _prefs;
    setState(() {
      _prefs = {..._prefs, key: value};
      _saving = true;
    });
    try {
      await SbmsApi.saveNotificationPreferences({
        for (final entry in _prefs.entries) entry.key: entry.value,
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _prefs = previous);
      showActionError(context, error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _signOutEverywhere() async {
    final auth = AuthScope.of(context, listen: false);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out everywhere?'),
        content: const Text(
          'Every active session, including this device, will be revoked.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out all'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ApiClient.instance.post('/auth/logout-all', body: const {});
    } catch (error) {
      if (mounted) showActionError(context, error);
    }
    await auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const SectionHeading('Language'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language, color: AppColors.primary),
                  title: const Text('English'),
                  trailing: settings.locale.languageCode == 'en'
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,
                  onTap: () => settings.setLocale('en'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.translate, color: AppColors.primary),
                  title: const Text('አማርኛ (Amharic)'),
                  trailing: settings.locale.languageCode == 'am'
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,
                  onTap: () => settings.setLocale('am'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeading('Notifications'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.all(18),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : _error != null
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text(_error!,
                                style: const TextStyle(color: AppColors.error)),
                            TextButton(
                              onPressed: _load,
                              child: const Text('Try again'),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          for (final entry in _fields.entries) ...[
                            SwitchListTile(
                              value: _prefs[entry.key] ?? false,
                              onChanged: _saving
                                  ? null
                                  : (value) => _toggle(entry.key, value),
                              title: Text(entry.value),
                              activeThumbColor: AppColors.primary,
                            ),
                            if (entry.key != _fields.keys.last)
                              const Divider(height: 1, indent: 16, endIndent: 16),
                          ],
                        ],
                      ),
          ),
          const SizedBox(height: 16),
          const SectionHeading('Security'),
          AppCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.phonelink_erase_outlined,
                  color: AppColors.primary),
              title: const Text('Sign out all devices'),
              subtitle: const Text('Revoke every active session for this account'),
              onTap: _signOutEverywhere,
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeading('About'),
          const AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ServiceBook 2.2.0',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                SizedBox(height: 6),
                Text(
                  'Verified service providers network. Bookings, check-ins and support are handled by the ServiceBook API.',
                  style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
