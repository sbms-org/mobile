import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/providers/security_settings_provider.dart';
import 'package:servicebook/core/api/auth_api.dart';
import 'package:servicebook/core/services/device_service.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:servicebook/widgets/shared/app_toast.dart';
import 'package:servicebook/features/profile/presentation/widgets/app_lock_sheet.dart';
import 'package:servicebook/features/profile/presentation/pages/change_password_page.dart';
import 'package:servicebook/features/profile/presentation/pages/login_activity_page.dart';
import 'package:servicebook/features/profile/presentation/pages/device_info_page.dart';

class SecurityPage extends ConsumerStatefulWidget {
  const SecurityPage({super.key});

  @override
  ConsumerState<SecurityPage> createState() => _SecurityPageState();
}

class _SecurityPageState extends ConsumerState<SecurityPage> {
  bool _isClearingCache = false;
  bool _isClearingHistory = false;
  bool _isCheckingUpdates = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(securitySettingsProvider.notifier).fetchSettings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final deviceService = ref.read(deviceServiceProvider);
    final settingsAsync = ref.watch(securitySettingsProvider);
    final settings = settingsAsync.value;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: settingsAsync.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader(l10n.accountSecurity),
                        const SizedBox(height: 16),
                        _buildSecurityOption(
                          context,
                          Iconsax.lock,
                          l10n.changePassword,
                          l10n.changePasswordDesc,
                          trailing: const Icon(Iconsax.arrow_right_3, size: 18, color: Colors.grey),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ChangePasswordPage()),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildSecurityOption(
                          context,
                          Iconsax.user_tag,
                          l10n.loginActivity,
                          l10n.loginActivityDesc,
                          trailing: const Icon(Iconsax.arrow_right_3, size: 18, color: Colors.grey),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const LoginActivityPage()),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildSecurityOption(
                          context,
                          Iconsax.shield,
                          l10n.appLock,
                          l10n.appLockDesc,
                          trailing: settings?.appLockPin != null
                              ? Switch(
                                  value: settings?.appLockEnabled ?? false,
                                  onChanged: (v) => _handleAppLockToggle(v, l10n),
                                  activeColor: AppColors.primary,
                                )
                              : const Icon(Iconsax.arrow_right_3, size: 18, color: Colors.grey),
                          onTap: () => _openAppLockSheet(),
                        ),

                        const SizedBox(height: 32),
                        _buildSectionHeader(l10n.verification),
                        const SizedBox(height: 16),
                        _buildSecurityOption(
                          context,
                          Iconsax.shield_tick,
                          l10n.twoFactorAuth,
                          l10n.twoFactorAuthDesc,
                          trailing: Switch(
                            value: settings?.twoFactorEnabled ?? false,
                            onChanged: (v) {
                              ref.read(securitySettingsProvider.notifier).updateTwoFactor(v);
                            },
                            activeColor: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildSecurityOption(
                          context,
                          Iconsax.device_message,
                          l10n.smsVerification,
                          l10n.smsVerificationDesc,
                          trailing: Switch(
                            value: settings?.smsVerificationEnabled ?? true,
                            onChanged: (v) {
                              ref.read(securitySettingsProvider.notifier).updateSmsVerification(v);
                            },
                            activeColor: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildSecurityOption(
                          context,
                          Iconsax.direct_notification,
                          l10n.emailVerification,
                          l10n.emailVerificationDesc,
                          trailing: Switch(
                            value: settings?.emailVerificationEnabled ?? true,
                            onChanged: (v) {
                              ref.read(securitySettingsProvider.notifier).updateEmailVerification(v);
                            },
                            activeColor: AppColors.primary,
                          ),
                        ),

                        const SizedBox(height: 32),
                        _buildSectionHeader(l10n.privacy),
                        const SizedBox(height: 16),
                        _buildSecurityOption(
                          context,
                          Iconsax.eye_slash,
                          l10n.hideBookingHistory,
                          l10n.hideBookingHistoryDesc,
                          trailing: Switch(
                            value: settings?.hideOrderHistory ?? false,
                            onChanged: (v) {
                              ref.read(securitySettingsProvider.notifier).updateHideOrderHistory(v);
                            },
                            activeColor: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildSecurityOption(
                          context,
                          Iconsax.data,
                          l10n.dataSharing,
                          l10n.dataSharingDesc,
                          trailing: Switch(
                            value: settings?.dataSharingEnabled ?? true,
                            onChanged: (v) {
                              ref.read(securitySettingsProvider.notifier).updateDataSharing(v);
                            },
                            activeColor: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildSecurityOption(
                          context,
                          Iconsax.gps,
                          l10n.locationServices,
                          l10n.locationServicesDesc,
                          trailing: Switch(
                            value: settings?.locationServicesEnabled ?? true,
                            onChanged: (v) {
                              ref.read(securitySettingsProvider.notifier).updateLocationServices(v);
                            },
                            activeColor: AppColors.primary,
                          ),
                        ),

                        const SizedBox(height: 32),
                        _buildSectionHeader(l10n.deviceSettings),
                        const SizedBox(height: 16),
                        _buildSecurityOption(
                          context,
                          Iconsax.refresh_2,
                          l10n.clearCache,
                          l10n.clearCacheDesc,
                          trailing: _isClearingCache
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Iconsax.trash, size: 18, color: Colors.grey),
                          onTap: () async {
                            setState(() => _isClearingCache = true);
                            await deviceService.clearCache();
                            setState(() => _isClearingCache = false);
                            if (mounted) {
                              AppToast.success(context, l10n.cacheCleared);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildSecurityOption(
                          context,
                          Iconsax.search_status,
                          l10n.clearSearchHistory,
                          l10n.clearSearchHistoryDesc,
                          trailing: _isClearingHistory
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Iconsax.trash, size: 18, color: Colors.grey),
                          onTap: () async {
                            setState(() => _isClearingHistory = true);
                            await deviceService.clearSearchHistory();
                            setState(() => _isClearingHistory = false);
                            if (mounted) {
                              AppToast.success(context, l10n.searchHistoryCleared);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildSecurityOption(
                          context,
                          Iconsax.cloud_plus,
                          l10n.appUpdates,
                          l10n.appUpdatesDesc,
                          trailing: _isCheckingUpdates
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Iconsax.arrow_right_3, size: 18, color: Colors.grey),
                          onTap: () async {
                            setState(() => _isCheckingUpdates = true);
                            await deviceService.checkForUpdates();
                            setState(() => _isCheckingUpdates = false);
                            if (mounted) {
                              AppToast.info(context, l10n.appUpToDate);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildSecurityOption(
                          context,
                          Iconsax.mobile,
                          l10n.deviceInfo,
                          l10n.deviceInfoDesc,
                          trailing: const Icon(Iconsax.arrow_right_3, size: 18, color: Colors.grey),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const DeviceInfoPage()),
                          ),
                        ),

                        const SizedBox(height: 32),
                        // const Divider(thickness: 2, color: Colors.red),
                        const SizedBox(height: 16),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            leading: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red.shade100,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(Iconsax.profile_delete, color: Colors.red, size: 20),
                            ),
                            title: Text(
                              l10n.deactivateAccount,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                            subtitle: Text(
                              l10n.deactivateAccountDesc,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: Colors.red.shade300,
                              ),
                            ),
                            trailing: const Icon(Iconsax.arrow_right_3, size: 18, color: Colors.red),
                            onTap: () => _handleDeactivateAccount(l10n),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final l10n = L10n.of(context);
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor: AppColors.primary,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        centerTitle: false,
        title: Text(
          l10n.securityPrivacy,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        background: Container(
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildSecurityOption(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle, {
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
        trailing: trailing,
      ),
    );
  }

  void _openAppLockSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const AppLockSheet(),
    );
  }

  Future<void> _handleAppLockToggle(bool enabled, L10n l10n) async {
    if (enabled) {
      final settings = ref.read(securitySettingsProvider).value;
      if (settings?.appLockPin == null) {
        _openAppLockSheet();
        return;
      }
    }
    ref.read(securitySettingsProvider.notifier).toggleAppLock(enabled);
  }

  Future<void> _handleDeactivateAccount(L10n l10n) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          l10n.deactivateAccount,
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.deactivateAccountConfirm,
              style: GoogleFonts.poppins(fontSize: 14),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 18, color: Colors.orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.deactivateAccountWarning,
                      style: GoogleFonts.poppins(fontSize: 12, color: Colors.orange.shade800),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel, style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(l10n.deactivateAccount, style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(securitySettingsProvider.notifier).deactivateAccount();
      await ref.read(authApiProvider).signOut();
      if (mounted) {
        AppToast.success(context, l10n.accountDeactivated);
      }
    }
  }
}
