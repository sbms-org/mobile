import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/providers/profile_provider.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class ChatSettingsPage extends ConsumerWidget {
  const ChatSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final profile = ref.watch(profileProvider).value;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(
          'Chat Settings',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSectionHeader('Notifications'),
          _buildSettingTile(
            icon: Iconsax.notification,
            title: 'Push Notifications',
            subtitle: 'Get alerts for new messages',
            trailing: Switch(value: true, onChanged: (v) {}, activeColor: AppColors.primary),
          ),
          _buildSettingTile(
            icon: Iconsax.volume_high,
            title: 'Message Sounds',
            subtitle: 'Play sound for incoming messages',
            trailing: Switch(value: true, onChanged: (v) {}, activeColor: AppColors.primary),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader('Privacy & Safety'),
          _buildSettingTile(
            icon: Iconsax.user_tick,
            title: 'Read Receipts',
            subtitle: 'Show when you\'ve seen messages',
            trailing: Switch(value: true, onChanged: (v) {}, activeColor: AppColors.primary),
          ),
          _buildSettingTile(
            icon: Iconsax.ghost,
            title: 'Online Status',
            subtitle: 'Show when you are active',
            trailing: Switch(value: true, onChanged: (v) {}, activeColor: AppColors.primary),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader('Data & Storage'),
          _buildSettingTile(
            icon: Iconsax.image,
            title: 'Media Auto-Download',
            subtitle: 'Automatically save incoming photos',
            trailing: Switch(value: false, onChanged: (v) {}, activeColor: AppColors.primary),
          ),
          _buildSettingTile(
            icon: Iconsax.trash,
            title: 'Clear All Chats',
            subtitle: 'Permanently delete all conversations',
            textColor: Colors.red,
            onTap: () {},
          ),
          const SizedBox(height: 40),
          Center(
            child: Text(
              'ServiceBook Chat v1.0.0',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 4),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppColors.textSecondary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    Color? textColor,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF0F2F8)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: (textColor ?? AppColors.primary).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: textColor ?? AppColors.primary, size: 22),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: textColor ?? AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        trailing: trailing,
      ),
    );
  }
}
