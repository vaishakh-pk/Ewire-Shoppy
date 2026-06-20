import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../application/product_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/product_grid_shimmer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_error_view.dart';

class CategoryProductsScreen extends ConsumerStatefulWidget {
  final String categorySlug;

  const CategoryProductsScreen({
    super.key,
    required this.categorySlug,
  });

  @override
  ConsumerState<CategoryProductsScreen> createState() =>
      _CategoryProductsScreenState();
}

class _CategoryProductsScreenState
    extends ConsumerState<CategoryProductsScreen> {
  String _sortBy = 'default';

  String _formatCategoryTitle(String slug) {
    if (slug == 'beauty') return 'Beauty Essentials';
    if (slug == 'kitchen-accessories') return 'Kitchen Appliances';
    if (slug == 'home-decoration') return 'Home Decor';
    return slug
        .split('-')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  static const _categoryColors = <String, Color>{
    'beauty': Color(0xFFEC4899),
    'fragrances': Color(0xFF10B981),
    'furniture': Color(0xFF3B82F6),
    'groceries': Color(0xFFF59E0B),
    'home-decoration': Color(0xFF8B5CF6),
    'kitchen-accessories': Color(0xFF06B6D4),
    'laptops': Color(0xFFEF4444),
    'mens-shirts': Color(0xFF22C55E),
    'smartphones': Color(0xFF6C35E8),
    'skin-care': Color(0xFFF472B6),
    'sports-accessories': Color(0xFFF97316),
  };

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider(widget.categorySlug));
    final title = _formatCategoryTitle(widget.categorySlug);
    final accentColor =
        _categoryColors[widget.categorySlug] ?? const Color(0xFF6C35E8);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerBg =
        isDark ? AppColors.darkBackground : const Color(0xFFF8F9FF);
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Scaffold(
      backgroundColor: headerBg,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        ),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: headerBg,
                border: Border(
                  bottom: BorderSide(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: Icon(
                              LucideIcons.arrowLeft,
                              size: 22,
                              color: textPrimary,
                            ),
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: GoogleFonts.poppins(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: textPrimary,
                                    height: 1.2,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                productsAsync.when(
                                  data: (r) => Text(
                                    '${r.products.length} products',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: textSecondary,
                                    ),
                                  ),
                                  loading: () => const ProductCountShimmer(),
                                  error: (_, __) => const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              LucideIcons.search,
                              size: 20,
                              color: textPrimary,
                            ),
                            onPressed: () => context.push('/search'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Sort chips
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  Text(
                    'Sort by:',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          _SortChip(
                            label: 'Default',
                            selected: _sortBy == 'default',
                            accentColor: accentColor,
                            onTap: () =>
                                setState(() => _sortBy = 'default'),
                          ),
                          const SizedBox(width: 8),
                          _SortChip(
                            label: 'Price ↑',
                            selected: _sortBy == 'price_asc',
                            accentColor: accentColor,
                            onTap: () =>
                                setState(() => _sortBy = 'price_asc'),
                          ),
                          const SizedBox(width: 8),
                          _SortChip(
                            label: 'Price ↓',
                            selected: _sortBy == 'price_desc',
                            accentColor: accentColor,
                            onTap: () =>
                                setState(() => _sortBy = 'price_desc'),
                          ),
                          const SizedBox(width: 8),
                          _SortChip(
                            label: 'Top Rated',
                            selected: _sortBy == 'rating',
                            accentColor: accentColor,
                            onTap: () =>
                                setState(() => _sortBy = 'rating'),
                          ),
                          const SizedBox(width: 8),
                          _SortChip(
                            label: 'Discount',
                            selected: _sortBy == 'discount',
                            accentColor: accentColor,
                            onTap: () =>
                                setState(() => _sortBy = 'discount'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Product grid
            Expanded(
              child: productsAsync.when(
                data: (response) {
                  if (response.products.isEmpty) {
                    return const AppEmptyState(
                      icon: LucideIcons.packageX,
                      title: 'No products found',
                      subtitle:
                          'There are no products in this category right now.',
                    );
                  }

                  final sorted = List.from(response.products);
                  if (_sortBy == 'price_asc') {
                    sorted.sort((a, b) => a.price.compareTo(b.price));
                  } else if (_sortBy == 'price_desc') {
                    sorted.sort((a, b) => b.price.compareTo(a.price));
                  } else if (_sortBy == 'rating') {
                    sorted.sort((a, b) => b.rating.compareTo(a.rating));
                  } else if (_sortBy == 'discount') {
                    sorted.sort((a, b) =>
                        b.discountPercentage.compareTo(a.discountPercentage));
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                    physics: const BouncingScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.68,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: sorted.length,
                    itemBuilder: (_, i) => ProductCard(product: sorted[i]),
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: ProductGridShimmer(count: 6),
                ),
                error: (e, _) => AppErrorView(
                  message: e.toString(),
                  onRetry: () =>
                      ref.invalidate(productsProvider(widget.categorySlug)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  const _SortChip({
    required this.label,
    required this.selected,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? accentColor
              : (isDark ? AppColors.darkSurface : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? accentColor
                : (isDark ? AppColors.darkBorder : const Color(0xFFE5E7EB)),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : [],
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected
                ? Colors.white
                : (isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary),
          ),
        ),
      ),
    );
  }
}
