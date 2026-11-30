import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/models/profile_model.dart';
import 'package:servicebook/core/providers/pharmacist_provider.dart';
import 'package:servicebook/features/auth/presentation/pages/auth_page.dart';
import 'package:servicebook/features/profile/presentation/pages/security_page.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import '../../../public/presentation/pages/notifications_page.dart';

class PharmacistProfileHeader extends ConsumerStatefulWidget {
  final Profile? profile;

  const PharmacistProfileHeader({super.key, this.profile});

  @override
  ConsumerState<PharmacistProfileHeader> createState() =>
      _PharmacistProfileHeaderState();
}

class _PharmacistProfileHeaderState
    extends ConsumerState<PharmacistProfileHeader> {
  Timer? _badgeTimer;

  @override
  void initState() {
    super.initState();
    if (widget.profile != null) {
      ref.read(pharmacistProvider.notifier).loadBadgeCounts();
      _badgeTimer = Timer.periodic(const Duration(seconds: 30), (_) {
        ref.read(pharmacistProvider.notifier).loadBadgeCounts();
      });
    }
  }

  @override
  void dispose() {
    _badgeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isAuthenticated = widget.profile != null;
    final l10n = L10n.of(context);
    final badgeCounts = ref.watch(pharmacistProvider.select((s) => s.badgeCounts));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primary.withOpacity(0.9),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Iconsax.verify, color: Colors.white, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      l10n.serviceProviderPortal,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  _buildBadgeIcon(
                    Iconsax.message_2,
                    badgeCounts.unreadMessages,
                    () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (context) => const NotificationsPage()));
                    },
                  ),
                  const SizedBox(width: 12),
                  _buildBadgeIcon(
                    Iconsax.receipt_2,
                    badgeCounts.pendingOrders + badgeCounts.pendingPrescriptions,
                    () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (context) => const SecurityPage()));
                    },
                  ),
                  const SizedBox(width: 12),
                  _buildRoundIcon(Iconsax.setting_2, () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (context) => const SecurityPage()));
                  }),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (isAuthenticated) _buildPharmacistHeader(context, widget.profile!, l10n)
          else _buildGuestHeader(context, l10n),
        ],
      ),
    );
  }

  Widget _buildBadgeIcon(IconData icon, int count, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          if (count > 0)
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                child: Text(
                  count > 99 ? '99+' : '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGuestHeader(BuildContext context, L10n l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.joinAsServiceProvider,
          style: GoogleFonts.poppins(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.serviceProviderHeaderDesc,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.white.withOpacity(0.8),
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const AuthPage()));
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            elevation: 0,
          ),
          child: Text(l10n.signInRegister, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildPharmacistHeader(BuildContext context, Profile profile, L10n l10n) {
    final pharmacyName = profile.pharmacy?.storeName ?? l10n.yourServiceProvider;
    final pharmacistName = '${profile.firstName ?? ""} ${profile.lastName ?? ""}'.trim();
    final logoUrl = profile.pharmacy?.storeLogo;
    final status = profile.pharmacy?.approvalStatus ?? 'pending';

    return Row(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: (logoUrl != null && logoUrl.isNotEmpty)
                ? Image.network(logoUrl, fit: BoxFit.cover)
                : Container(
                    color: Colors.white,
                    child: const Icon(Iconsax.hospital, color: AppColors.primary, size: 32),
                  ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                pharmacyName,
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                pharmacistName.isEmpty ? l10n.manageProfile : l10n.serviceProviderNameLabel(pharmacistName),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(status).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _getStatusColor(status).withOpacity(0.5)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _getStatusColor(status),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _getLocalizedStatus(status, l10n).toUpperCase(),
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getLocalizedStatus(String status, L10n l10n) {
    switch (status.toLowerCase()) {
      case 'approved': return l10n.approved;
      case 'pending': return l10n.pending;
      case 'rejected': return l10n.rejected;
      default: return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.greenAccent;
      case 'pending':
        return Colors.orangeAccent;
      case 'rejected':
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }

  Widget _buildRoundIcon(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}
