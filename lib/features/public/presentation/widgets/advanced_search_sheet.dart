import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/models/product_model.dart';
import 'package:servicebook/core/models/product_with_flag.dart';
import 'package:servicebook/core/providers/product_provider.dart';
import 'package:servicebook/widgets/shared/product_card.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class AdvancedSearchSheet extends StatefulWidget {
  const AdvancedSearchSheet({super.key});

  @override
  State<AdvancedSearchSheet> createState() => _AdvancedSearchSheetState();
}

class _AdvancedSearchSheetState extends State<AdvancedSearchSheet> {
  final TextEditingController _searchController = TextEditingController();

  // Custom filter states
  String _selectedCategory = 'All';
  RangeValues _priceRange = const RangeValues(0, 10000);
  bool _prescriptionNeeded = false;
  bool _inStockOnly = true;
  bool _discountedOnly = false;
  double _minRating = 0.0;
  String _sortBy = 'newest';

  void _resetFilters() {
    setState(() {
      _selectedCategory = 'All';
      _priceRange = const RangeValues(0, 10000);
      _prescriptionNeeded = false;
      _inStockOnly = true;
      _discountedOnly = false;
      _minRating = 0.0;
      _sortBy = 'newest';
      _searchController.clear();
    });
  }

  List<ProductWithFlag> _applySort(
    List<ProductWithFlag> items,
    String sortBy,
  ) {
    final sorted = List<ProductWithFlag>.from(items);
    if (sortBy == 'price_low') {
      sorted.sort((a, b) => a.product.price.compareTo(b.product.price));
    } else if (sortBy == 'price_high') {
      sorted.sort((a, b) => b.product.price.compareTo(a.product.price));
    } else if (sortBy == 'rating') {
      sorted.sort((a, b) => b.product.rating.compareTo(a.product.rating));
    }
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);

    return Consumer(
      builder: (context, ref, child) {
        final productsAsync = ref.watch(
          combinedProductsProvider(
            ProductParams(
              search: _searchController.text.isEmpty
                  ? null
                  : _searchController.text,
              categoryId: _selectedCategory == 'All' ? null : _selectedCategory,
              minPrice: _priceRange.start,
              maxPrice: _priceRange.end,
              minRating: _minRating,
              prescriptionRequired: _prescriptionNeeded ? true : null,
              inStock: _inStockOnly ? true : null,
              limit: 50,
            ),
          ),
        );
        final categoriesAsync = ref.watch(categoriesProvider);

        return Container(
          height: MediaQuery.of(context).size.height * 0.9,
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(32),
              topRight: Radius.circular(32),
            ),
          ),
          child: Column(
            children: [
              // Drag handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 16, bottom: 16),
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              // Premium Search Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: l10n.searchMedicationsConditions,
                            hintStyle: GoogleFonts.poppins(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                            prefixIcon: const Icon(
                              Iconsax.search_normal_1,
                              color: AppColors.primary,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          onChanged: (val) => setState(() {}),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Column: Advanced Filters
                    Container(
                      width: 130,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          right: BorderSide(
                            color: Colors.grey.withValues(alpha: 0.1),
                          ),
                        ),
                      ),
                      child: ListView(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        children: [
                          _buildFilterSection(l10n.categories, [
                            _buildRadioFilter(
                              l10n, 'All', l10n.all,
                              groupValue: _selectedCategory,
                              onChanged: (v) => _selectedCategory = v,
                            ),
                            ...categoriesAsync.when(
                              data: (cats) => cats
                                  .map(
                                    (c) => _buildRadioFilter(
                                      l10n, c.id, c.name,
                                      groupValue: _selectedCategory,
                                      onChanged: (v) => _selectedCategory = v,
                                    ),
                                  )
                                  .toList(),
                              loading: () => [
                                const Center(child: LinearProgressIndicator()),
                              ],
                              error: (_, __) => [Text(l10n.error(''))],
                            ),
                          ]),
                          const Divider(),
                          _buildFilterSection(l10n.priceRange, [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ETB ${_priceRange.start.toInt()} - ${_priceRange.end.toInt()}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  RangeSlider(
                                    values: _priceRange,
                                    min: 0,
                                    max: 10000,
                                    divisions: 100,
                                    activeColor: AppColors.primary,
                                    onChanged: (val) =>
                                        setState(() => _priceRange = val),
                                  ),
                                ],
                              ),
                            ),
                          ]),
                          const Divider(),
                          _buildFilterSection('Sort By', [
                            _buildRadioFilter(
                              l10n, 'newest', 'Newest',
                              groupValue: _sortBy,
                              onChanged: (v) => _sortBy = v,
                            ),
                            _buildRadioFilter(
                              l10n, 'price_low', 'Price: Low-High',
                              groupValue: _sortBy,
                              onChanged: (v) => _sortBy = v,
                            ),
                            _buildRadioFilter(
                              l10n, 'price_high', 'Price: High-Low',
                              groupValue: _sortBy,
                              onChanged: (v) => _sortBy = v,
                            ),
                            _buildRadioFilter(
                              l10n, 'rating', 'Top Rated',
                              groupValue: _sortBy,
                              onChanged: (v) => _sortBy = v,
                            ),
                          ]),
                          const Divider(),
                          _buildFilterSection(l10n.availability, [
                            _buildCheckboxFilter(
                              l10n.inStockOnly,
                              _inStockOnly,
                              (v) => setState(() => _inStockOnly = v!),
                            ),
                            _buildCheckboxFilter(
                              l10n.requiresPrescription,
                              _prescriptionNeeded,
                              (v) => setState(() => _prescriptionNeeded = v!),
                            ),
                            _buildCheckboxFilter(
                              'Discounted Only',
                              _discountedOnly,
                              (v) => setState(() => _discountedOnly = v!),
                            ),
                          ]),
                          const Divider(),
                          _buildFilterSection(l10n.ratingLabel, [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    '${_minRating.toStringAsFixed(1)}+',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  Expanded(
                                    child: Slider(
                                      value: _minRating,
                                      min: 0,
                                      max: 5,
                                      divisions: 10,
                                      activeColor: AppColors.primary,
                                      onChanged: (v) =>
                                          setState(() => _minRating = v),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ]),
                          const Divider(),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: _resetFilters,
                                icon: const Icon(Iconsax.refresh, size: 14),
                                label: Text(
                                  'Reset Filters',
                                  style: GoogleFonts.poppins(fontSize: 10),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  side: BorderSide(
                                    color: AppColors.primary.withValues(alpha: 0.3),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Right Column: Results Stream
                    Expanded(
                      child: productsAsync.when(
                        data: (items) {
                          var filtered = items.where((e) {
                            if (_discountedOnly &&
                                e.product.discountPrice == null) {
                              return false;
                            }
                            return true;
                          }).toList();

                          filtered = _applySort(filtered, _sortBy);

                          if (filtered.isEmpty) {
                            return Center(
                              child: Text(
                                'No products found',
                                style: GoogleFonts.poppins(color: Colors.grey),
                              ),
                            );
                          }

                          return GridView.builder(
                            padding: const EdgeInsets.all(12),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount:
                                      2,
                                  mainAxisSpacing: 10,
                                  crossAxisSpacing: 10,
                                  childAspectRatio: 0.7,
                                ),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              return ProductCard(
                                product: filtered[index].product,
                                small: true,
                                isFeatured: filtered[index].isFeatured,
                              );
                            },
                          );
                        },
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (err, stack) =>
                            Center(child: Text('Error: $err')),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
        ),
        ...children,
      ],
    );
  }

  Widget _buildRadioFilter(
    L10n l10n,
    String value,
    String label, {
    String? groupValue,
    ValueChanged<String>? onChanged,
  }) {
    final selected = groupValue != null ? groupValue == value : _selectedCategory == value;
    final handleTap = onChanged ?? (v) => setState(() => _selectedCategory = v);
    return InkWell(
      onTap: () => setState(() => handleTap(value)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Icon(
              selected ? Iconsax.verify : Iconsax.verify,
              color: selected
                  ? AppColors.primary
                  : Colors.grey.withValues(alpha: 0.3),
              size: 16,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: selected
                      ? AppColors.textPrimary
                      : Colors.grey,
                  fontWeight: selected
                      ? FontWeight.bold
                      : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckboxFilter(
    String label,
    bool value,
    ValueChanged<bool?> onChanged,
  ) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: Checkbox(
                value: value,
                onChanged: onChanged,
                activeColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}
