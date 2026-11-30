import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/providers/privacy_conditions_provider.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class PrivacyConditionsDialog extends ConsumerStatefulWidget {
  const PrivacyConditionsDialog({super.key});

  @override
  ConsumerState<PrivacyConditionsDialog> createState() => _PrivacyConditionsDialogState();
}

class _PrivacyConditionsDialogState extends ConsumerState<PrivacyConditionsDialog> {
  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isLandscape ? 48 : 16,
        vertical: isLandscape ? 32 : 48,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 40,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context),
            Expanded(
              child: _buildContent(context, l10n),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 20, 20, 20),
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Iconsax.shield_tick, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Privacy & Conditions',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Please review before continuing',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, L10n l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSection(l10n.privacyPolicyLastUpdated, l10n.privacyPolicyIntro, isHeader: true),
                const SizedBox(height: 24),
                _buildSection(
                  l10n.privacyPolicySection1Title,
                  l10n.privacyPolicySection1Content,
                ),
                const SizedBox(height: 20),
                _buildSection(
                  l10n.privacyPolicySection2Title,
                  l10n.privacyPolicySection2Content,
                ),
                const SizedBox(height: 20),
                _buildSection(
                  l10n.privacyPolicySection3Title,
                  l10n.privacyPolicySection3Content,
                ),
                const SizedBox(height: 20),
                _buildSection(
                  l10n.privacyPolicySection4Title,
                  l10n.privacyPolicySection4Content,
                ),
              ],
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            border: Border(top: BorderSide(color: Colors.grey.shade200)),
          ),
          child: ElevatedButton.icon(
            onPressed: _handleAccept,
            icon: const Icon(Iconsax.tick_circle, size: 22),
            label: Text(
              l10n.iUnderstandAccept,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSection(
    String title,
    String content, {
    bool isHeader = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: isHeader ? 14 : 16,
            fontWeight: isHeader ? FontWeight.w500 : FontWeight.bold,
            color: isHeader ? AppColors.textSecondary : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: GoogleFonts.poppins(
            fontSize: 13,
            height: 1.6,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Future<void> _handleAccept() async {
    await ref.read(privacyConditionsProvider.notifier).accept();
    if (mounted) Navigator.pop(context);
  }
}
