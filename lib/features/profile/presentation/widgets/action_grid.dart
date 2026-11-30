import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/chats_page.dart';
import 'package:servicebook/features/public/presentation/pages/notifications_page.dart';
import 'package:servicebook/core/providers/wishlist_provider.dart';
import 'package:servicebook/features/public/presentation/pages/wishlist_page.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../pages/history_page.dart';
import '../pages/bookmarks_page.dart';
import '../pages/coupons_page.dart';

class ActionGrid extends ConsumerWidget {
  const ActionGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSmallAction(context, Iconsax.clock, l10n.history, const HistoryPage()),
          Consumer(
            builder: (context, ref, child) {
              final wishlistItems = ref.watch(wishlistProvider).value ?? [];
              return _buildSmallAction(
                context,
                Iconsax.heart,
                l10n.wishlist,
                const WishlistPage(),
                badge: wishlistItems.isEmpty ? null : wishlistItems.length.toString(),
              );
            },
          ),
          _buildSmallAction(context, Iconsax.ticket, l10n.coupons, const CouponsPage()),
          _buildSmallAction(context, Iconsax.shop, l10n.bookmarks, const BookmarksPage()),
          _buildSmallAction(context, Iconsax.notification, l10n.alerts, const NotificationsPage()),
          _buildSmallAction(context, Iconsax.messages, l10n.chats, const ChatsPage()),
        ],
      ),
    );
  }

  Widget _buildSmallAction(
    BuildContext context,
    IconData icon,
    String label,
    Widget destination, {
    String? badge,
  }) {
    return Expanded(
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => destination),
          );
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, color: AppColors.primary, size: 18),
                if (badge != null)
                  Positioned(
                    right: -6,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.white, width: 1.2),
                      ),
                      child: Text(
                        badge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 6,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 8.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
