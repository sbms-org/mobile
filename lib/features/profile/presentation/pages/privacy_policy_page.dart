import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/providers/privacy_conditions_provider.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class PrivacyPolicyPage extends ConsumerStatefulWidget {
  const PrivacyPolicyPage({super.key});

  @override
  ConsumerState<PrivacyPolicyPage> createState() => _PrivacyPolicyPageState();
}

class _PrivacyPolicyPageState extends ConsumerState<PrivacyPolicyPage> {
  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final status = ref.watch(privacyConditionsProvider).value;
    final accepted = status?.accepted ?? false;
    final acceptedAt = status?.acceptedAt;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection(
                    context,
                    l10n.privacyPolicyLastUpdated,
                    l10n.privacyPolicyIntro,
                    isHeader: true,
                  ),
                  const SizedBox(height: 32),
                  _buildSection(
                    context,
                    l10n.privacyPolicySection1Title,
                    l10n.privacyPolicySection1Content,
                    icon: Iconsax.user_tag,
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    context,
                    l10n.privacyPolicySection2Title,
                    l10n.privacyPolicySection2Content,
                    icon: Iconsax.data,
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    context,
                    l10n.privacyPolicySection3Title,
                    l10n.privacyPolicySection3Content,
                    icon: Iconsax.share,
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    context,
                    l10n.privacyPolicySection4Title,
                    l10n.privacyPolicySection4Content,
                    icon: Iconsax.status_up,
                  ),
                  const SizedBox(height: 32),
                  accepted
                      ? _buildAcceptedIndicator(context, acceptedAt)
                      : _buildAcceptButton(context),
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
          l10n.privacyPolicy,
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

  Widget _buildSection(
    BuildContext context,
    String title,
    String content, {
    bool isHeader = false,
    IconData? icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            margin: const EdgeInsets.only(bottom: 12),
            child: Icon(icon, color: AppColors.primary, size: 24),
          ),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: isHeader ? 16 : 18,
            fontWeight: isHeader ? FontWeight.w500 : FontWeight.bold,
            color: isHeader ? AppColors.textSecondary : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          content,
          style: GoogleFonts.poppins(
            fontSize: 14,
            height: 1.6,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildAcceptButton(BuildContext context) {
    final l10n = L10n.of(context);
    return Center(
      child: TextButton.icon(
        onPressed: _handleAccept,
        icon: const Icon(Iconsax.tick_circle, size: 24),
        label: Text(
          l10n.iUnderstandAccept,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          backgroundColor: AppColors.primary.withOpacity(0.05),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }

  Widget _buildAcceptedIndicator(BuildContext context, DateTime? acceptedAt) {
    final l10n = L10n.of(context);
    return Column(
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Iconsax.tick_circle, size: 20, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  l10n.iUnderstandAccept,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (acceptedAt != null) ...[
          const SizedBox(height: 8),
          Text(
            '${l10n.acceptedSince} ${DateFormat.yMMMd().format(acceptedAt.toLocal())}',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _handleAccept() async {
    await ref.read(privacyConditionsProvider.notifier).accept();
  }
}
