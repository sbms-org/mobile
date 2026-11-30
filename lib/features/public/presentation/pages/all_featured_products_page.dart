import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:servicebook/core/providers/product_provider.dart';
import 'package:servicebook/core/models/product_model.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/widgets/shared/product_card.dart';

import 'package:servicebook/l10n/generated/L10n.dart';

class AllFeaturedProductsPage extends ConsumerStatefulWidget {
  const AllFeaturedProductsPage({super.key});

  @override
  ConsumerState<AllFeaturedProductsPage> createState() => _AllFeaturedProductsPageState();
}

class _AllFeaturedProductsPageState extends ConsumerState<AllFeaturedProductsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _sortBy = 'newest'; // newest, price_low, price_high, rating

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(
      combinedProductsProvider(ProductParams(limit: 50)),
    );
    final l10n = L10n.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(l10n),
          _buildSearchAndFilter(l10n),
          productsAsync.when(
            data: (items) {
              var filteredItems = items.where((p) =>
                  p.product.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

              // Sort
              if (_sortBy == 'price_low') {
                filteredItems.sort((a, b) => a.product.price.compareTo(b.product.price));
              } else if (_sortBy == 'price_high') {
                filteredItems.sort((a, b) => b.product.price.compareTo(a.product.price));
              } else if (_sortBy == 'rating') {
                filteredItems.sort((a, b) => b.product.rating.compareTo(a.product.rating));
              }

              if (filteredItems.isEmpty) {
                return _buildEmptyState(l10n);
              }

              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.7,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      return ProductCard(
                        product: filteredItems[index].product,
                        isFeatured: filteredItems[index].isFeatured,
                      );
                    },
                    childCount: filteredItems.length,
                  ),
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, stack) => SliverFillRemaining(
              child: Center(child: Text(l10n.error(err.toString()))),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildAppBar(L10n l10n) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.primary,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
        title: Text(
          l10n.featuredServices,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                AppColors.primary.withValues(alpha: 0.1),
                AppColors.background,
              ],
            ),
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildSearchAndFilter(L10n l10n) {
    return SliverToBoxAdapter(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: InputDecoration(
                  hintText: l10n.searchFeaturedServices,
                  hintStyle: GoogleFonts.poppins(color: Colors.grey, fontSize: 14),
                  prefixIcon: const Icon(Iconsax.search_normal, color: AppColors.primary, size: 20),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              children: [
                _buildFilterChip(l10n.newest, 'newest', Iconsax.clock),
                _buildFilterChip(l10n.priceLowToHigh, 'price_low', Iconsax.arrow_up_1),
                _buildFilterChip(l10n.priceHighToLow, 'price_high', Iconsax.arrow_down),
                _buildFilterChip(l10n.topRated, 'rating', Iconsax.star),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value, IconData icon) {
    final isSelected = _sortBy == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        label: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
        avatar: Icon(
          icon,
          size: 14,
          color: isSelected ? Colors.white : AppColors.textSecondary,
        ),
        backgroundColor: Colors.white,
        selectedColor: AppColors.primary,
        checkmarkColor: Colors.white,
        onSelected: (selected) {
          if (selected) {
            setState(() => _sortBy = value);
          }
        },
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? AppColors.primary : AppColors.cardBorder,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(L10n l10n) {
    return SliverFillRemaining(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Iconsax.box_search, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              l10n.noItemsMatchSearch,
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
