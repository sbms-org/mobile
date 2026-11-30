import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:servicebook/core/api/auth_api.dart';
import 'package:servicebook/core/providers/profile_provider.dart';
import 'package:servicebook/core/providers/featured_product_provider.dart';
import 'package:servicebook/features/auth/presentation/pages/auth_page.dart';
import 'package:servicebook/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:servicebook/features/profile/presentation/pages/security_page.dart';
import 'package:servicebook/features/profile/presentation/pages/help_center_page.dart';
import 'package:servicebook/features/public/presentation/pages/notifications_page.dart';
import 'package:servicebook/features/profile/presentation/pages/about_us_page.dart';
import 'package:servicebook/features/profile/presentation/pages/privacy_policy_page.dart';
import 'package:servicebook/features/pharmacist/presentation/widgets/pharmacist_profile_header.dart';
import 'package:servicebook/core/providers/ui_provider.dart';
import 'package:servicebook/features/pharmacist/presentation/widgets/pharmacist_order_stat_grid.dart';
import 'package:servicebook/features/pharmacist/presentation/widgets/pharmacist_action_grid.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/models/profile_model.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'edit_pharmacy_profile_page.dart';
import 'boost_product_page.dart';

class PharmacistProfilePage extends ConsumerWidget {
  const PharmacistProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    final l10n = L10n.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: profileAsync.when(
        data: (profile) => _buildProfileContent(context, ref, profile, l10n),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => _buildProfileContent(context, ref, null, l10n),
      ),
    );
  }

  Widget _buildProfileContent(
    BuildContext context,
    WidgetRef ref,
    Profile? profile,
    L10n l10n,
  ) {
    final bool isAuthenticated = profile != null;

    return SingleChildScrollView(
      child: Column(
        children: [
          PharmacistProfileHeader(profile: profile),
          const SizedBox(height: 12),

          // Business Stats
          const PharmacistOrderStatGrid(),

          // Actions Section
          const PharmacistActionGrid(),

          const SizedBox(height: 8),

          // Subscription Status Banner
          if (profile?.pharmacy != null)
            _buildSubscriptionBanner(context, ref, profile!.pharmacy!.id),

          // Boosting Products Banner
          if (profile?.pharmacy != null)
            _buildBoostingBanner(context, ref, profile!.pharmacy!.id),

          const SizedBox(height: 8),

          // Main Menu Items
          _buildMenuSection(context, [
            {
              'icon': Iconsax.user,
              'title': l10n.personalInformation,
              'onTap': isAuthenticated
                  ? () => _navigateToEditProfile(context, profile!)
                  : null,
              'locked': !isAuthenticated,
            },
            {
              'icon': Iconsax.hospital,
              'title': l10n.serviceProviderProfile,
              'onTap': isAuthenticated
                  ? () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const EditPharmacyProfilePage(),
                        ),
                      )
                  : null,
              'locked': !isAuthenticated,
              'color': AppColors.primary,
              'isSpecial': true,
            },
            {
              'icon': Iconsax.shop,
              'title': l10n.switchToCustomerView,
              'onTap': () {
                ref.read(appViewModeProvider.notifier).setMode(AppViewMode.customer);
              },
              'color': AppColors.primary,
              'isSpecial': true,
            },
          ]),

          const SizedBox(height: 16),

          _buildMenuSection(context, [
            {
              'icon': Iconsax.notification,
              'title': l10n.notifications,
              'onTap': () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const NotificationsPage()),
                  ),
            },
            {
              'icon': Iconsax.shield_tick,
              'title': l10n.securityPrivacy,
              'onTap': () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SecurityPage()),
                  ),
            },
            {
              'icon': Iconsax.message_question,
              'title': l10n.helpCenter,
              'onTap': () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const HelpCenterPage()),
                  ),
            },
          ]),

          const SizedBox(height: 16),

          _buildMenuSection(context, [
            {
              'icon': Iconsax.info_circle,
              'title': l10n.aboutServiceBook,
              'onTap': () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AboutUsPage()),
                  ),
            },
            {
              'icon': Iconsax.document_text,
              'title': l10n.privacyPolicy,
              'onTap': () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PrivacyPolicyPage(),
                    ),
                  ),
            },
          ]),

          if (isAuthenticated) ...[
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ElevatedButton(
                onPressed: () => _handleLogout(context, ref, l10n),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error.withOpacity(0.1),
                  foregroundColor: AppColors.error,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  l10n.logout,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],

          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildSubscriptionBanner(
    BuildContext context,
    WidgetRef ref,
    String pharmacyId,
  ) {
    final subscriptionAsync = ref.watch(subscriptionStatusProvider(pharmacyId));
    return subscriptionAsync.when(
      data: (subscription) {
        final isActive = subscription != null && subscription['status'] == 'active';
        final isTrial = subscription?['is_trial'] == true;
        final endDate = subscription?['subscription_end_date'] != null
            ? DateTime.parse(subscription!['subscription_end_date'] as String)
            : null;
        final daysLeft = endDate != null
            ? endDate.difference(DateTime.now()).inDays
            : 0;

        Color bgColor;
        Color borderColor;
        Color textColor;
        IconData icon;
        String title;
        String subtitle;

        if (isTrial) {
          bgColor = const Color(0xFF7B1FA2).withOpacity(0.06);
          borderColor = const Color(0xFF7B1FA2).withOpacity(0.2);
          textColor = const Color(0xFF7B1FA2);
          icon = Iconsax.timer;
          title = 'Free Trial Active';
          subtitle = daysLeft >= 0
              ? '$daysLeft day${daysLeft == 1 ? '' : 's'} remaining'
              : 'Trial ended — subscribe to continue';
        } else if (isActive) {
          bgColor = Colors.green.withOpacity(0.06);
          borderColor = Colors.green.withOpacity(0.2);
          textColor = Colors.green;
          icon = Iconsax.tick_circle;
          title = 'Subscription Active';
          subtitle = '$daysLeft days remaining';
        } else {
          bgColor = Colors.orange.withOpacity(0.06);
          borderColor = Colors.orange.withOpacity(0.2);
          textColor = Colors.orange;
          icon = Iconsax.warning_2;
          title = 'No Active Subscription';
          subtitle = 'Subscribe to access full features';
        }

        return GestureDetector(
          onTap: () => _showWebRedirectDialog(context, 'subscription'),
          child: Container(
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Icon(icon, color: textColor, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isTrial ? 'Trial' : 'Web',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
              ],
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildBoostingBanner(
    BuildContext context,
    WidgetRef ref,
    String pharmacyId,
  ) {
    final featuredCountAsync = ref.watch(activeFeaturedCountProvider(pharmacyId));
    return featuredCountAsync.when(
      data: (count) {
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const BoostProductPage()),
            );
          },
          child: Container(
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.amber.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                const Icon(Iconsax.star, color: Colors.amber, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Product Boosting',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        count > 0
                            ? '$count product(s) boosted'
                            : 'Boost products to increase visibility',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: count > 0 ? Colors.green : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
              ],
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  void _showWebRedirectDialog(BuildContext context, String feature) {
    final isSubscription = feature == 'subscription';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Icon(
              isSubscription ? Iconsax.global : Iconsax.star,
              color: AppColors.primary,
              size: 22,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isSubscription ? 'Subscription Management' : 'Product Boosting',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Iconsax.info_circle, color: AppColors.primary, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isSubscription
                          ? 'Manage your full subscription on the ServiceBook Seller Web Platform.'
                          : 'Boost and feature your products on the ServiceBook Seller Web Platform.',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (isSubscription) ...[
              _buildDialogFeature('View & upgrade subscription plan'),
              _buildDialogFeature('Manage auto-renewal settings'),
              _buildDialogFeature('View payment history'),
            ] else ...[
              _buildDialogFeature('Select products to boost'),
              _buildDialogFeature('Choose boost duration (30-365 days)'),
              _buildDialogFeature('Track boost performance analytics'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Iconsax.global, size: 16),
            label: const Text('Open Web Platform'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogFeature(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Iconsax.tick_circle, size: 16, color: Colors.green),
          const SizedBox(width: 10),
          Text(text, style: GoogleFonts.poppins(fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildMenuSection(
    BuildContext context,
    List<Map<String, dynamic>> items,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: items.map((item) {
          final bool isLocked = item['locked'] ?? false;
          final bool isSpecial = item['isSpecial'] ?? false;

          return ListTile(
            onTap: isLocked ? null : item['onTap'],
            leading: Icon(
              item['icon'],
              color: isSpecial ? (item['color'] ?? AppColors.primary) : AppColors.primary,
              size: 22,
            ),
            title: Text(
              item['title'],
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: isSpecial ? FontWeight.bold : FontWeight.w500,
                color: isLocked ? Colors.grey : AppColors.textPrimary,
              ),
            ),
            trailing: const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
          );
        }).toList(),
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref, L10n l10n) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.logout),
        content: Text(l10n.logoutConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.logout, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authApiProvider).signOut();
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const AuthPage()),
          (route) => false,
        );
      }
    }
  }

  void _navigateToEditProfile(BuildContext context, Profile profile) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditProfilePage(profile: profile),
      ),
    );
  }
}
