import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/providers/pharmacist_provider.dart';
import '../../../../core/services/pharmacist_service.dart';
import '../../../../core/models/product_model.dart';
import 'add_edit_medication_page.dart';
import 'package:servicebook/features/pharmacist/presentation/widgets/pharmacist_page_header.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:servicebook/widgets/shared/app_toast.dart';

class PharmacistMedicationListPage extends ConsumerStatefulWidget {
  const PharmacistMedicationListPage({super.key});

  @override
  ConsumerState<PharmacistMedicationListPage> createState() => _PharmacistMedicationListPageState();
}

class _PharmacistMedicationListPageState extends ConsumerState<PharmacistMedicationListPage> {
  String _searchQuery = '';
  String _statusFilter = 'all';
  Set<String> _featuredProductIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final hasData = ref.read(pharmacistProvider).medications.isNotEmpty;
      ref.read(pharmacistProvider.notifier).loadMedications(silent: hasData);
      _loadFeaturedIds();
    });
  }

  Future<void> _loadFeaturedIds() async {
    final service = ref.read(pharmacistServiceProvider);
    final ids = await service.getActiveFeaturedProductIds();
    if (mounted) setState(() => _featuredProductIds = ids);
  }

  Future<void> _refresh() async {
    await ref.read(pharmacistProvider.notifier).loadMedications(silent: true);
    await _loadFeaturedIds();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pharmacistProvider);
    final l10n = L10n.of(context);

    final filteredMedications = state.medications.where((m) {
      final matchesSearch = m.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesStatus = _statusFilter == 'all' || m.approvalStatus == _statusFilter;
      return matchesSearch && matchesStatus;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          PharmacistPageHeader(title: l10n.inventory),
          _buildSearchAndFilter(l10n, state.medications),
          if (state.error != null)
            Container(
              padding: const EdgeInsets.all(8),
              color: Colors.red.shade100,
              width: double.infinity,
              child: Text(state.error!, style: const TextStyle(color: Colors.red)),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: state.isLoading && state.medications.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : filteredMedications.isEmpty
                      ? _buildEmptyState(l10n)
                      : _buildMedicationList(filteredMedications, l10n),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddMedication(),
        backgroundColor: AppColors.primary,
        child: const Icon(Iconsax.add, color: Colors.white),
      ),
    );
  }

  Widget _buildSearchAndFilter(L10n l10n, List<Product> allMedications) {
    final counts = {
      'all': allMedications.length,
      'approved': allMedications.where((m) => m.approvalStatus == 'approved').length,
      'pending': allMedications.where((m) => m.approvalStatus == 'pending').length,
      'rejected': allMedications.where((m) => m.approvalStatus == 'rejected').length,
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      color: AppColors.surface,
      child: Column(
        children: [
          TextField(
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: '${l10n.search}...',
              prefixIcon: const Icon(Iconsax.search_normal, size: 20),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () => setState(() => _searchQuery = ''),
                    )
                  : null,
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildFilterChip('All (${counts['all']})', 'all'),
                const SizedBox(width: 8),
                _buildFilterChip('Approved (${counts['approved']})', 'approved'),
                const SizedBox(width: 8),
                _buildFilterChip('Pending (${counts['pending']})', 'pending'),
                const SizedBox(width: 8),
                _buildFilterChip('Rejected (${counts['rejected']})', 'rejected'),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final active = _statusFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _statusFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? AppColors.primary : AppColors.cardBorder),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildMedicationList(List<Product> medications, L10n l10n) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      itemCount: medications.length,
      itemBuilder: (context, index) {
        final medication = medications[index];
        return _buildMedicationCard(medication, l10n);
      },
    );
  }

  Widget _buildMedicationCard(Product medication, L10n l10n) {
    final isLowStock = medication.quantity <= (medication.lowStockThreshold ?? 5);
    final isFeatured = _featuredProductIds.contains(medication.id);
    final totalRevenue = (medication.soldCount ?? 0) * medication.price;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _navigateToEditMedication(medication),
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top section: image + info
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: 90,
                      height: 90,
                      child: medication.images.isNotEmpty
                          ? Image.network(medication.images.first, fit: BoxFit.cover)
                          : Container(
                              color: AppColors.background,
                              child: const Icon(Iconsax.image, color: Colors.grey, size: 32),
                            ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                medication.name,
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (medication.prescriptionRequired)
                              Container(
                                margin: const EdgeInsets.only(left: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'Rx',
                                  style: GoogleFonts.poppins(
                                    color: Colors.red,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        // Dosage + Category
                        Text(
                          '${medication.dosage ?? 'N/A'} • ${medication.categories?.name ?? 'Uncategorized'}',
                          style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        // Status + Featured tags
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            _buildStatusBadge(medication.approvalStatus),
                            if (isFeatured) _buildFeaturedBadge(),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Divider
            Divider(height: 1, color: AppColors.cardBorder.withOpacity(0.5)),
            // Bottom section: price, stock, stats
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              child: Row(
                children: [
                  // Price
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ETB ${medication.price.toStringAsFixed(2)}',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppColors.primary,
                        ),
                      ),
                      if (medication.discountPrice != null && medication.discountPrice! < medication.price)
                        Text(
                          'ETB ${medication.discountPrice!.toStringAsFixed(2)}',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  // Stock
                  Row(
                    children: [
                      Icon(
                        Iconsax.box,
                        size: 14,
                        color: isLowStock ? Colors.red : Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${medication.quantity} ${isLowStock ? 'left' : 'units'}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: isLowStock ? Colors.red : AppColors.textSecondary,
                          fontWeight: isLowStock ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  // Sold count
                  if ((medication.soldCount ?? 0) > 0)
                    Row(
                      children: [
                        Icon(Iconsax.arrow_up, size: 14, color: Colors.grey),
                        const SizedBox(width: 2),
                        Text(
                          '${medication.soldCount} sold',
                          style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            // Actions row
            Container(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _navigateToEditMedication(medication),
                      icon: const Icon(Iconsax.edit_2, size: 14),
                      label: Text('Edit', style: GoogleFonts.poppins(fontSize: 11)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: BorderSide(color: AppColors.primary.withOpacity(0.3)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmDelete(medication, l10n),
                      icon: const Icon(Iconsax.trash, size: 14),
                      label: Text('Delete', style: GoogleFonts.poppins(fontSize: 11)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: BorderSide(color: Colors.red.withOpacity(0.3)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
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

  Widget _buildStatusBadge(String status) {
    final (Color bg, Color fg, String label) = switch (status.toLowerCase()) {
      'approved' => (Colors.green.withOpacity(0.1), Colors.green, 'Approved'),
      'pending' => (Colors.orange.withOpacity(0.1), Colors.orange, 'Pending Approval'),
      'rejected' => (Colors.red.withOpacity(0.1), Colors.red, 'Rejected'),
      _ => (Colors.grey.withOpacity(0.1), Colors.grey, status),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 5, height: 5, decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
          const SizedBox(width: 4),
          Text(label, style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.bold, color: fg)),
        ],
      ),
    );
  }

  Widget _buildFeaturedBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.shade400, Colors.orange.shade400],
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Iconsax.star, size: 10, color: Colors.white),
          const SizedBox(width: 3),
          Text('Ad', style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildEmptyState(L10n l10n) {
    final isFiltered = _searchQuery.isNotEmpty || _statusFilter != 'all';
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(isFiltered ? Iconsax.search_normal_1 : Iconsax.box_search, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            isFiltered ? 'No matching products' : 'No medications yet',
            style: GoogleFonts.poppins(color: Colors.grey[500]),
          ),
          const SizedBox(height: 24),
          if (!isFiltered)
            SizedBox(
              width: 240,
              child: ElevatedButton(
                onPressed: () => _navigateToAddMedication(),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(l10n.addMedicine),
              ),
            ),
        ],
      ),
    );
  }

  void _navigateToAddMedication() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const AddEditMedicationPage()),
    );
  }

  void _navigateToEditMedication(Product medication) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddEditMedicationPage(medication: medication),
      ),
    );
  }

  void _confirmDelete(Product medication, L10n l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteMedication),
        content: Text(l10n.deleteMedicationConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(pharmacistProvider.notifier).deleteMedication(medication.id);
              if (mounted && ref.read(pharmacistProvider).error == null) {
                AppToast.success(context, l10n.medicationDeleted);
                _loadFeaturedIds();
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
