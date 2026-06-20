import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../application/category_provider.dart';
import '../../application/product_filter_provider.dart';
import '../../application/product_provider.dart';
import '../widgets/category_tab_shimmer.dart';
import '../widgets/product_card.dart';
import '../widgets/product_grid_shimmer.dart';
import '../widgets/promo_banner_carousel.dart';
import '../../../../shared/widgets/app_error_view.dart';
import '../../../../shared/widgets/app_logo.dart';

class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  final RefreshController _refreshController = RefreshController(
    initialRefresh: false,
  );
  final ScrollController _scrollController = ScrollController();
  String? _pendingScrollResetCategory;

  @override
  void dispose() {
    _refreshController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    void resetOffset() {
      if (!mounted || !_scrollController.hasClients) return;
      if (_scrollController.offset > 0) {
        _scrollController.jumpTo(0);
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      resetOffset();
      if (!mounted) return;
      if (!_scrollController.hasClients || _scrollController.offset > 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) => resetOffset());
      }
    });
  }

  void _selectCategory(String? slug) {
    final current = ref.read(selectedCategoryProvider);
    if (current == slug) return;
    _pendingScrollResetCategory = slug;
    ref.read(selectedCategoryProvider.notifier).state = slug;
    _scrollToTop();
  }

  void _onRefresh() async {
    final selectedCategory = ref.read(selectedCategoryProvider);
    ref.invalidate(productsProvider(selectedCategory));
    ref.invalidate(categoriesProvider);
    try {
      await ref.read(productsProvider(selectedCategory).future);
      await ref.read(categoriesProvider.future);
    } catch (_) {}
    if (mounted) {
      _refreshController.refreshCompleted();
    }
  }

  IconData _getOutlineIcon(String? slug) {
    if (slug == null) return LucideIcons.sparkles;
    switch (slug.toLowerCase()) {
      case 'beauty':
        return LucideIcons.smile;
      case 'fragrances':
        return LucideIcons.droplets;
      case 'furniture':
        return LucideIcons.home;
      case 'home-decoration':
        return LucideIcons.palette;
      case 'groceries':
        return LucideIcons.shoppingCart;
      case 'laptops':
        return LucideIcons.laptop;
      case 'smartphones':
        return LucideIcons.smartphone;
      case 'tablets':
        return LucideIcons.tablet;
      case 'mobile-accessories':
        return LucideIcons.headphones;
      case 'mens-shirts':
        return LucideIcons.shirt;
      case 'womens-dresses':
        return LucideIcons.gem;
      case 'tops':
        return LucideIcons.tag;
      case 'mens-shoes':
        return LucideIcons.footprints;
      case 'womens-shoes':
        return LucideIcons.zap;
      case 'sports-accessories':
        return LucideIcons.trophy;
      case 'womens-bags':
        return LucideIcons.shoppingBag;
      case 'womens-jewellery':
        return LucideIcons.crown;
      case 'motorcycle':
        return LucideIcons.bike;
      case 'vehicle':
        return LucideIcons.car;
      case 'sunglasses':
        return LucideIcons.glasses;
      case 'mens-watches':
        return LucideIcons.watch;
      case 'womens-watches':
        return LucideIcons.clock;
      case 'kitchen-accessories':
        return LucideIcons.utensils;
      default:
        return LucideIcons.layoutGrid;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final productsAsync = ref.watch(productsProvider(selectedCategory));
    final categoriesAsync = ref.watch(categoriesProvider);

    ref.listen<String?>(selectedCategoryProvider, (previous, next) {
      if (previous == next) return;
      _pendingScrollResetCategory = next;
      _scrollToTop();
    });

    ref.listen(productsProvider(selectedCategory), (previous, next) {
      if (_pendingScrollResetCategory != selectedCategory) return;
      next.whenOrNull(
        data: (_) {
          _pendingScrollResetCategory = null;
          _scrollToTop();
        },
      );
    });

    final String gridTitle;
    if (selectedCategory == null) {
      gridTitle = 'Popular Products';
    } else {
      final categoryName = categoriesAsync.maybeWhen(
        data: (cats) {
          final match = cats.where((c) => c.slug == selectedCategory);
          return match.isNotEmpty ? match.first.displayName : '';
        },
        orElse: () => '',
      );
      gridTitle = categoryName.isNotEmpty
          ? '$categoryName Products'
          : 'Products';
    }

    final headerBgColor = context.backgroundColor;

    final onSurfaceColor = context.textPrimary;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness:
              context.isDarkMode ? Brightness.light : Brightness.dark,
          statusBarBrightness:
              context.isDarkMode ? Brightness.dark : Brightness.light,
        ),
        child: Column(
          children: [
            // STICKY HEADER WITH APP THEME
            Container(
              decoration: BoxDecoration(
                color: headerBgColor,
                border: Border(
                  bottom: BorderSide(
                    color: context.borderColor,
                    width: 1,
                  ),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    // App Logo and Name Row (Above Address)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Row(
                        children: [
                          const AppLogo(size: 24, borderRadius: 6),
                          const SizedBox(width: 8),
                          Text(
                            'Ewire Shoppy',
                            style: GoogleFonts.poppins(
                              color: onSurfaceColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Location Pin Address Row
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.mapPin,
                            color: primaryColor,
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'HOME',
                            style: TextStyle(
                              color: onSurfaceColor,
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'VK Infinity, Kallingal Road, Th...',
                                    style: TextStyle(
                                      color: onSurfaceColor.withValues(
                                        alpha: 0.7,
                                      ),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Icon(
                                  LucideIcons.chevronDown,
                                  color: onSurfaceColor.withValues(alpha: 0.7),
                                  size: 14,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Search Row
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                      child: GestureDetector(
                        onTap: () => context.push('/search'),
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: context.surfaceColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: context.borderColor,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 12),
                              Icon(
                                LucideIcons.search,
                                color: context.textSecondary,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Search for products, brands...',
                                style: TextStyle(
                                  color: context.textHint,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Categories Sticky Tabbar Row
                    categoriesAsync.when(
                      data: (cats) {
                        final allTabs = [
                          _CategoryTabData(
                            label: 'For You',
                            icon: LucideIcons.sparkles,
                            slug: null,
                          ),
                          ...cats
                              .take(8)
                              .map(
                                (cat) => _CategoryTabData(
                                  label: cat.displayName,
                                  icon: _getOutlineIcon(cat.slug),
                                  slug: cat.slug,
                                ),
                              ),
                        ];

                        return Container(
                          height: 60,
                          margin: const EdgeInsets.only(top: 4),
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: allTabs.length,
                            itemBuilder: (context, index) {
                              final tab = allTabs[index];
                              final isSelected = selectedCategory == tab.slug;
                              return _CategoryTab(
                                label: tab.label,
                                icon: tab.icon,
                                isSelected: isSelected,
                                onTap: () => _selectCategory(tab.slug),
                              );
                            },
                          ),
                        );
                      },
                      loading: () => const CategoryTabShimmer(),
                      error: (_, __) => const SizedBox(height: 60),
                    ),
                  ],
                ),
              ),
            ),

            // SCROLLABLE HOMEPAGE GRID & BANNERS
            Expanded(
              child: SmartRefresher(
                enablePullDown: true,
                header: ClassicHeader(
                  idleText: 'pull down to refresh',
                  releaseText: 'release to refresh',
                  refreshingText: 'refreshing',
                  completeText: 'refresh to complete',
                  textStyle: TextStyle(
                    fontSize: 12,
                    color: context.textSecondary,
                  ),
                ),
                controller: _refreshController,
                onRefresh: _onRefresh,
                child: CustomScrollView(
                  key: ValueKey(selectedCategory ?? 'for-you'),
                  controller: _scrollController,
                  slivers: [
                    // Promo Banner Carousel (Only on For You tab)
                    if (selectedCategory == null)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.only(top: 12, bottom: 8),
                          child: PromoBannerCarousel(),
                        ),
                      ),

                    // Popular Products Title Section
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      sliver: SliverToBoxAdapter(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              gridTitle,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                  ),
                            ),
                            if (selectedCategory == null)
                              const Text(
                                'See all',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    // Products Grid
                    productsAsync.when(
                      data: (response) {
                        if (response.products.isEmpty) {
                          return const SliverToBoxAdapter(
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.all(40),
                                child: Text('No products found'),
                              ),
                            ),
                          );
                        }
                        return SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                          sliver: SliverGrid(
                            delegate: SliverChildBuilderDelegate(
                              (ctx, i) =>
                                  ProductCard(product: response.products[i]),
                              childCount: response.products.length,
                            ),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.68,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                          ),
                        );
                      },
                      loading: () => const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: ProductGridShimmer(count: 6),
                        ),
                      ),
                      error: (e, _) => SliverToBoxAdapter(
                        child: AppErrorView(
                          message: e.toString(),
                          onRetry: () => ref.invalidate(
                            productsProvider(selectedCategory),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTabData {
  final String label;
  final IconData icon;
  final String? slug;

  const _CategoryTabData({required this.label, required this.icon, this.slug});
}

class _CategoryTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryTab({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = context.adaptiveColor(
      AppColors.primary,
      AppColors.primaryLight,
    );
    final inactiveColor = context.textSecondary;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(right: 18),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? activeColor : inactiveColor,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                color: isSelected ? activeColor : inactiveColor,
              ),
            ),
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: isSelected ? 24 : 0,
              height: 3,
              decoration: BoxDecoration(
                color: activeColor,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
