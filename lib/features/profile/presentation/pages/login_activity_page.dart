import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class LoginActivityPage extends ConsumerWidget {
  const LoginActivityPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);

    // Mock data - in production, you'd fetch from Supabase auth sessions
    final sessions = [
      _SessionData(
        device: 'iPhone 15 Pro',
        browser: 'Safari',
        location: 'Addis Ababa, Ethiopia',
        lastActive: '2 minutes ago',
        isCurrent: true,
        icon: Iconsax.mobile,
      ),
      _SessionData(
        device: 'Windows 11',
        browser: 'Chrome 124',
        location: 'Addis Ababa, Ethiopia',
        lastActive: '3 hours ago',
        isCurrent: false,
        icon: Iconsax.monitor,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          l10n.loginActivityTitle,
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: sessions.length,
        itemBuilder: (context, index) {
          final session = sessions[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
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
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: session.isCurrent
                      ? AppColors.primary.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  session.icon,
                  color: session.isCurrent ? AppColors.primary : Colors.grey,
                  size: 20,
                ),
              ),
              title: Text(
                session.device,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    '${session.browser} · ${session.location}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Active ${session.lastActive}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: session.isCurrent ? AppColors.primary : Colors.grey,
                    ),
                  ),
                ],
              ),
              trailing: session.isCurrent
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Current',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  : IconButton(
                      icon: const Icon(Iconsax.close_circle, size: 18, color: Colors.red),
                      onPressed: () {},
                    ),
            ),
          );
        },
      ),
    );
  }
}

class _SessionData {
  final String device;
  final String browser;
  final String location;
  final String lastActive;
  final bool isCurrent;
  final IconData icon;

  const _SessionData({
    required this.device,
    required this.browser,
    required this.location,
    required this.lastActive,
    required this.isCurrent,
    required this.icon,
  });
}
