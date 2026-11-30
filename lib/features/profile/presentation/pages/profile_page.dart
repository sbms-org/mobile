import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:servicebook/core/api/auth_api.dart';
import 'package:servicebook/core/providers/profile_provider.dart';
import 'package:servicebook/core/providers/loyalty_provider.dart';
import 'package:servicebook/core/providers/privacy_conditions_provider.dart';
import 'package:servicebook/features/auth/presentation/pages/auth_page.dart';
import 'package:servicebook/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:servicebook/features/profile/presentation/pages/loyalty_points_page.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/registration_page.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/dashboard_page.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/pending_page.dart';
import 'package:servicebook/core/constants/app_constants.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:servicebook/widgets/shared/language_selection_dialog.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/profile_model.dart';
import 'shipping_address_page.dart';
import 'payment_methods_page.dart';
import 'security_page.dart';
import 'help_center_page.dart';
import 'about_us_page.dart';
import 'privacy_policy_page.dart';
import 'package:servicebook/features/public/presentation/pages/notifications_page.dart';
import 'package:servicebook/core/providers/ui_provider.dart';
import 'package:servicebook/features/public/presentation/pages/public_home_page.dart';
import '../widgets/profile_header.dart';
import '../widgets/order_stat_grid.dart';
import '../widgets/action_grid.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: profileAsync.when(
        data: (profile) => _buildProfileContent(context, ref, profile),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => _buildProfileContent(context, ref, null),
      ),
    );
  }

  Widget _buildProfileContent(
    BuildContext context,
    WidgetRef ref,
    Profile? profile,
  ) {
    final l10n = L10n.of(context);
    final bool isAuthenticated = profile != null;
    final bool isPharmacist =
        isAuthenticated && profile.role == AppConstants.sellerRole;
    final bool privacyAccepted = ref.watch(privacyConditionsProvider).value?.accepted ?? false;

    return SingleChildScrollView(
      child: Column(
        children: [
          ProfileHeader(profile: profile),
          const SizedBox(height: 12),

          // Orders Section
          const OrderStatGrid(),

          // Actions Section
          const ActionGrid(),

          // Promo Banner
          _buildPromoBanner(context),

          // Service Points (Gamification)
          if (isAuthenticated) _buildPointSection(context, ref, profile),

          const SizedBox(height: 12),

          // Main Menu Items (Modernized)
          _buildMenuSection(context, [
            {
              'icon': Iconsax.user,
              'title': l10n.profileInformation,
              'onTap': isAuthenticated
                  ? () => _navigateToEditProfile(context, profile!)
                  : null,
              'locked': !isAuthenticated,
            },
            // {
            //   'icon': Iconsax.location,
            //   'title': l10n.preferredLocation,
            //   'onTap': () => Navigator.push(
            //     context,
            //     MaterialPageRoute(
            //       builder: (context) => const LocationSelectionPage(),
            //     ),
            //   ),
            //   'locked': !isAuthenticated,
            // },
            {
              'icon': Iconsax.routing,
              'title': l10n.shippingAddresses,
              'onTap': isAuthenticated
                  ? () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ShippingAddressPage(),
                      ),
                    )
                  : null,
              'locked': !isAuthenticated,
            },
            {
              'icon': Iconsax.wallet,
              'title': l10n.paymentMethods,
              'onTap': isAuthenticated
                  ? () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PaymentMethodsPage(),
                      ),
                    )
                  : null,
              'locked': !isAuthenticated,
            },
          ]),

          const SizedBox(height: 16),

          _buildMenuSection(context, [
            {
              'icon': isPharmacist ? Iconsax.category : Iconsax.shop,
              'title': isPharmacist
                  ? (profile.pharmacy?.approvalStatus == 'approved'
                      ? l10n.serviceProviderDashboard
                      : l10n.checkAccountStatus)
                  : l10n.registerServiceProvider,
              'onTap': isAuthenticated
                  ? () => _handlePharmacyNavigation(context, ref, profile)
                  : null,
              'locked': !isAuthenticated,
              'color': AppColors.primaryDark,
              'isSpecial': true,
            },
            {
              'icon': Iconsax.language_square,
              'title': l10n.language,
              'onTap': () => showModalBottomSheet(
                context: context,
                backgroundColor: Colors.transparent,
                builder: (context) => const LanguageSelectionDialog(),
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
                'trailing': Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (privacyAccepted ? Colors.grey : Colors.orange).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  privacyAccepted ? 'Accepted' : 'Not Accepted',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: privacyAccepted ? Colors.grey : Colors.orange,
                  ),
                ),
              ),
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
                onPressed: () => _handleLogout(context, ref),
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

  Widget _buildPromoBanner(BuildContext context) {
    final l10n = L10n.of(context);
    return GestureDetector(
      onTap: () => _showFirstOrderDealDialog(context),
      child: Container(
        margin: const EdgeInsets.fromLTRB(24, 12, 24, 12),
        height: 80,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF2193b0), Color(0xFF6dd5ed)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2193b0).withOpacity(0.2),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -10,
              top: -10,
              child: Icon(
                Iconsax.health,
                size: 110,
                color: Colors.white.withOpacity(0.15),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.firstBookingDeal,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.firstBookingDealDesc,
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFirstOrderDealDialog(BuildContext context) {
    final l10n = L10n.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Icon(Iconsax.health, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              l10n.firstBookingDeal,
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.firstBookingDealDesc,
              style: GoogleFonts.poppins(fontSize: 14),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Iconsax.copy, color: Colors.green, size: 18),
                  const SizedBox(width: 8),
                  SelectableText(
                    'WELCOME20',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      letterSpacing: 2,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Use code at checkout to get 20% OFF on your first prescription order.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => const PublicHomePage(initialIndex: 0),
                      ),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Order Now',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPointSection(BuildContext context, WidgetRef ref, Profile? profile) {
    final l10n = L10n.of(context);
    final loyaltyState = ref.watch(loyaltyProvider);
    final totalPoints = loyaltyState.points?.pointsBalance ?? 0;
    final tier = loyaltyState.points?.tier ?? 'bronze';

    return GestureDetector(
      onTap: () {
        ref.read(loyaltyProvider.notifier).loadPoints();
        ref.read(loyaltyProvider.notifier).loadTransactions();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const LoyaltyPointsPage()),
        );
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(24, 12, 24, 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4E5),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFFFB74D).withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Color(0xFFFFB74D),
                shape: BoxShape.circle,
              ),
              child: const Icon(Iconsax.star, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.loyaltyPoints,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '$totalPoints points available',
                    style: GoogleFonts.poppins(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (tier != 'bronze')
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  tier[0].toUpperCase() + tier.substring(1),
                  style: GoogleFonts.poppins(
                    color: const Color(0xFFF57C00),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            Text(
              l10n.collect,
              style: GoogleFonts.poppins(
                color: const Color(0xFFF57C00),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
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
          final Widget? customTrailing = item['trailing'] as Widget?;

          return ListTile(
            onTap: isLocked
                ? () => _showLoginRequiredDialog(context)
                : item['onTap'],
            leading: Icon(item['icon'], color: AppColors.primary, size: 22),
            title: Text(
              item['title'],
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: isSpecial ? FontWeight.bold : FontWeight.w500,
                color: isLocked ? Colors.grey : AppColors.textPrimary,
              ),
            ),
            trailing: customTrailing ?? (isLocked
                ? const Icon(Icons.lock_outline, size: 16, color: Colors.grey)
                : const Icon(Icons.chevron_right, size: 18, color: Colors.grey)),
          );
        }).toList(),
      ),
    );
  }

  void _showLoginRequiredDialog(BuildContext context) {
    final l10n = L10n.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.loginRequired),
        content: Text(l10n.loginRequiredDesc),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AuthPage()),
              );
            },
            child: Text(l10n.login),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final l10n = L10n.of(context);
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
    if (confirmed == true) await ref.read(authApiProvider).signOut();
  }

  void _navigateToEditProfile(BuildContext context, Profile profile) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditProfilePage(profile: profile),
      ),
    );
  }

  void _handlePharmacyNavigation(BuildContext context, WidgetRef ref, Profile? profile) {
    if (profile == null) return;
    if (profile.role == AppConstants.sellerRole) {
      // Switch to seller view mode
      ref.read(appViewModeProvider.notifier).setMode(AppViewMode.seller);
      return;
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const PharmacistRegistrationPage(),
        ),
      );
    }
  }
}
