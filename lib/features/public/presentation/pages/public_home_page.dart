import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servicebook/features/cart/presentation/pages/cart_page.dart';
import 'package:servicebook/features/orders/presentation/pages/my_orders_page.dart';
import 'package:servicebook/features/pharmacy/presentation/pages/pharmacy_catalog_page.dart';
import 'package:servicebook/features/profile/presentation/pages/profile_page.dart';
import 'package:servicebook/features/public/presentation/widgets/privacy_conditions_dialog.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers/privacy_conditions_provider.dart';
import '../../../../core/providers/profile_provider.dart';
import 'home_tab.dart';

class PublicHomePage extends ConsumerStatefulWidget {
  final int initialIndex;
  const PublicHomePage({super.key, this.initialIndex = 0});

  @override
  ConsumerState<PublicHomePage> createState() => _PublicHomePageState();
}

class _PublicHomePageState extends ConsumerState<PublicHomePage> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkPrivacyConditions();
    });
  }

  Future<void> _checkPrivacyConditions() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    final notifier = ref.read(privacyConditionsProvider.notifier);
    await notifier.checkStatus();
    if (!mounted) return;
    final accepted = ref.read(privacyConditionsProvider).value?.accepted ?? false;
    if (!accepted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const PrivacyConditionsDialog(),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final profileAsync = ref.watch(profileProvider);
    final bool isSeller = profileAsync.value?.role == AppConstants.sellerRole;

    final List<Widget> pages = [
      const HomeTab(),
      const PharmacyCatalogPage(),
      if (!isSeller) const CartPage(),
      if (!isSeller) const MyOrdersPage(),
      const ProfilePage(),
    ];

    final List<BottomNavigationBarItem> items = [
      BottomNavigationBarItem(
        icon: const Icon(Iconsax.home),
        activeIcon: const Icon(Iconsax.home_1, color: AppColors.primary),
        label: l10n.home,
      ),
      BottomNavigationBarItem(
        icon: const Icon(Iconsax.hospital),
        activeIcon: const Icon(Iconsax.hospital, color: AppColors.primary),
        label: l10n.serviceProvidersTab,
      ),
      if (!isSeller)
        BottomNavigationBarItem(
          icon: const Icon(Iconsax.shopping_bag),
          activeIcon: const Icon(Iconsax.shopping_bag, color: AppColors.primary),
          label: l10n.cart,
        ),
      if (!isSeller)
        BottomNavigationBarItem(
          icon: const Icon(Icons.timelapse),
          activeIcon: const Icon(Icons.timelapse, color: AppColors.primary),
          label: l10n.track,
        ),
      BottomNavigationBarItem(
        icon: const Icon(Iconsax.user),
        activeIcon: const Icon(Iconsax.user, color: AppColors.primary),
        label: l10n.profile,
      ),
    ];

    if (_selectedIndex >= pages.length) {
      _selectedIndex = 0;
    }
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          showUnselectedLabels: true,
          items: items,
        ),
      ),
    );
  }
}
