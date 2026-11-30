import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/models/profile_model.dart';
import 'package:servicebook/features/auth/presentation/pages/auth_page.dart';
import 'package:servicebook/features/public/presentation/pages/notifications_page.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import '../pages/security_page.dart';

class ProfileHeader extends StatelessWidget {
  final Profile? profile;

  const ProfileHeader({super.key, this.profile});

  @override
  Widget build(BuildContext context) {
    final bool isAuthenticated = profile != null;
    final l10n = L10n.of(context);
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildRoundIcon(Iconsax.setting_2, () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const SecurityPage()));
              }),
              const SizedBox(width: 12),
              _buildRoundIcon(Iconsax.notification, () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsPage()));
              }),
            ],
          ),
          const SizedBox(height: 10),
          if (isAuthenticated) _buildAuthenticatedHeader(context, profile!, l10n)
          else _buildGuestHeader(context, l10n),
        ],
      ),
    );
  }

  Widget _buildGuestHeader(BuildContext context, L10n l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.welcome,
          style: GoogleFonts.poppins(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.onboardingDesc1, // Or a more specific string if available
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
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
          child: Text(l10n.signInRegister, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildAuthenticatedHeader(BuildContext context, Profile profile, L10n l10n) {
    final name = '${profile.firstName ?? ""} ${profile.lastName ?? ""}'.trim();
    final imageUrl = profile.profilePictureUrl;

    return Row(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            image: DecorationImage(
              image: (imageUrl != null && imageUrl.isNotEmpty)
                  ? NetworkImage(imageUrl)
                  : const NetworkImage('https://cdn-icons-png.flaticon.com/512/149/149071.png'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.isEmpty ? l10n.serviceBookUser : name,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                profile.email,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRoundIcon(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}
