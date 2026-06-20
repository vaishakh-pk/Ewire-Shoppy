import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../features/products/application/category_provider.dart';

class CategoryTheme {
  final Color cardBg;
  final Color accentColor;

  const CategoryTheme({
    required this.cardBg,
    required this.accentColor,
  });

  Color cardBackground({required bool isDark}) {
    if (!isDark) return cardBg;
    // Tint the dark surface with the category accent so cards stay
    // colorful and distinct without using the light-mode pastels.
    return Color.lerp(AppColors.darkSurface, accentColor, 0.22)!;
  }
}

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  static const int _bannerCount = 3;
  static const int _initialBannerPage = 9999; // start aligned for infinite carousel looping

  late final PageController _pageController;
  int _currentBannerIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _initialBannerPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  static final _categoryIcons = <String, IconData>{
    'beauty': LucideIcons.sparkles,
    'fragrances': LucideIcons.droplets,
    'furniture': LucideIcons.armchair,
    'groceries': LucideIcons.shoppingBag,
    'home-decoration': LucideIcons.home,
    'kitchen-accessories': LucideIcons.utensils,
    'laptops': LucideIcons.laptop,
    'mens-shirts': LucideIcons.shirt,
    'mens-shoes': LucideIcons.footprints,
    'mens-watches': LucideIcons.watch,
    'mobile-accessories': LucideIcons.headphones,
    'motorcycle': LucideIcons.bike,
    'skin-care': LucideIcons.heart,
    'smartphones': LucideIcons.smartphone,
    'sports-accessories': LucideIcons.trophy,
    'sunglasses': LucideIcons.glasses,
    'tablets': LucideIcons.tablet,
    'tops': LucideIcons.tag,
    'vehicle': LucideIcons.car,
    'womens-bags': LucideIcons.shoppingBag,
    'womens-dresses': LucideIcons.gem,
    'womens-jewellery': LucideIcons.crown,
    'womens-shoes': LucideIcons.zap,
    'womens-watches': LucideIcons.clock,
  };

  static const _themes = <String, CategoryTheme>{
    'beauty': CategoryTheme(
      cardBg: Color(0xFFFFF0F3),
      accentColor: Color(0xFFEC4899),
    ),
    'fragrances': CategoryTheme(
      cardBg: Color(0xFFECFDF5),
      accentColor: Color(0xFF10B981),
    ),
    'furniture': CategoryTheme(
      cardBg: Color(0xFFEFF6FF),
      accentColor: Color(0xFF3B82F6),
    ),
    'groceries': CategoryTheme(
      cardBg: Color(0xFFFFFBEB),
      accentColor: Color(0xFFF59E0B),
    ),
    'home-decoration': CategoryTheme(
      cardBg: Color(0xFFF5F3FF),
      accentColor: Color(0xFF8B5CF6),
    ),
    'kitchen-accessories': CategoryTheme(
      cardBg: Color(0xFFECFEFF),
      accentColor: Color(0xFF06B6D4),
    ),
    'laptops': CategoryTheme(
      cardBg: Color(0xFFFFF1F2),
      accentColor: Color(0xFFEF4444),
    ),
    'mens-shirts': CategoryTheme(
      cardBg: Color(0xFFF0FDF4),
      accentColor: Color(0xFF22C55E),
    ),
  };

  static const _fallbackThemes = [
    CategoryTheme(cardBg: Color(0xFFFFF0F3), accentColor: Color(0xFFEC4899)),
    CategoryTheme(cardBg: Color(0xFFECFDF5), accentColor: Color(0xFF10B981)),
    CategoryTheme(cardBg: Color(0xFFEFF6FF), accentColor: Color(0xFF3B82F6)),
    CategoryTheme(cardBg: Color(0xFFFFFBEB), accentColor: Color(0xFFF59E0B)),
    CategoryTheme(cardBg: Color(0xFFF5F3FF), accentColor: Color(0xFF8B5CF6)),
    CategoryTheme(cardBg: Color(0xFFECFEFF), accentColor: Color(0xFF06B6D4)),
    CategoryTheme(cardBg: Color(0xFFFFF1F2), accentColor: Color(0xFFEF4444)),
    CategoryTheme(cardBg: Color(0xFFF0FDF4), accentColor: Color(0xFF22C55E)),
  ];

  int _getProductCount(String slug) {
    switch (slug) {
      case 'beauty':
        return 1392;
      case 'fragrances':
        return 2020;
      case 'furniture':
        return 1863;
      case 'groceries':
        return 1863;
      case 'home-decoration':
        return 905;
      case 'kitchen-accessories':
        return 1533;
      case 'laptops':
        return 456;
      case 'mens-shirts':
        return 786;
      default:
        return (slug.length * 157) % 1500 + 300;
    }
  }

  String _getCategoryDescription(String slug) {
    switch (slug) {
      case 'beauty':
        return 'Makeup, Skincare,\nHair care & more';
      case 'fragrances':
        return 'Perfumes, Deodorants\n& Body mists';
      case 'furniture':
        return 'Living Room, Bedroom,\nOffice & more';
      case 'groceries':
        return 'Food, Beverages,\nSnacks & more';
      case 'home-decoration':
        return 'Wall Decor, Lights,\nPlants & more';
      case 'kitchen-accessories':
        return 'Cookware, Storage,\nTools & more';
      default:
        return 'Explore top collections\n& new arrivals';
    }
  }


  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final formatter = NumberFormat('#,###');

    final bannerColors = [
      [const Color(0xFFF5F3FF), const Color(0xFFEDE9FE)], // lavender
      [const Color(0xFFFFF0F3), const Color(0xFFFFECEC)], // pink
      [const Color(0xFFECFEFF), const Color(0xFFE0F7FA)], // cyan
    ];
    final bannerColorsDark = [
      [const Color(0xFF2E1065), const Color(0xFF4C1D95)], // lavender
      [const Color(0xFF2A1840), const Color(0xFF452A55)], // soft rose-mauve
      [const Color(0xFF083344), const Color(0xFF155E75)], // cyan
    ];
    final bannerTags = ['NEW COLLECTION', 'TRENDING NOW', 'BEST SELLER'];
    final bannerTitles = [
      'Refresh your space\nwith new arrivals',
      'Elevate your beauty\nroutine today',
      'Cook like a chef\nwith top cookware',
    ];
    final bannerSubtitles = [
      'Shop the latest trends',
      'Up to 40% off premium brands',
      'Explore premium kitchenware',
    ];
    final bannerImages = [
      'assets/images/promo_banner_chair.png',
      'assets/images/beauty_3d.png',
      'assets/images/kitchen_accessories_3d.png',
    ];
    final bannerIcons = [
      LucideIcons.armchair,
      LucideIcons.sparkles,
      LucideIcons.utensils,
    ];

    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // DISCOVER HEADER WITH NOTIFICATION BELL
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Discover',
                            style: GoogleFonts.poppins(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                              color: isDark ? Colors.white : AppColors.lightTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Find everything you love',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('No new notifications'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark ? AppColors.darkBorder : const Color(0xFFE5E7EB),
                          ),
                          boxShadow: isDark
                              ? []
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.03),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                        ),
                        child: Icon(
                          LucideIcons.bell,
                          size: 20,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // CAPSULE SEARCH BAR
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : const Color(0xFFE5E7EB),
                    ),
                    boxShadow: isDark
                        ? []
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      Icon(
                        LucideIcons.search,
                        size: 20,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => context.push('/search'),
                          child: Text(
                            'Search for products or categories',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: isDark ? AppColors.darkTextHint : AppColors.lightTextHint,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          LucideIcons.sliders,
                          size: 20,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                        onPressed: () {
                          context.push('/search');
                        },
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
              ),

              // SCROLLABLE CONTAINER
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // INTERACTIVE CAROUSEL
                      SizedBox(
                        height: 180,
                        child: PageView.builder(
                          controller: _pageController,
                          onPageChanged: (idx) {
                            setState(() {
                              _currentBannerIndex = idx % _bannerCount;
                            });
                          },
                          itemBuilder: (ctx, idx) {
                            final bannerIndex = idx % _bannerCount;
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: isDark
                                      ? bannerColorsDark[bannerIndex]
                                      : bannerColors[bannerIndex],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: isDark ? AppColors.darkBorder : Colors.transparent,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: Stack(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(20.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: isDark
                                                  ? Colors.white.withValues(alpha: 0.1)
                                                  : Colors.white.withValues(alpha: 0.8),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              bannerTags[bannerIndex],
                                              style: GoogleFonts.poppins(
                                                color: const Color(0xFF6C35E8),
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            bannerTitles[bannerIndex],
                                            style: GoogleFonts.poppins(
                                              color: isDark ? Colors.white : const Color(0xFF1E1B4B),
                                              fontSize: 18,
                                              fontWeight: FontWeight.w800,
                                              height: 1.25,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            bannerSubtitles[bannerIndex],
                                            style: GoogleFonts.poppins(
                                              color: isDark
                                                  ? AppColors.darkTextSecondary
                                                  : AppColors.lightTextSecondary,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          GestureDetector(
                                            onTap: () => context.go('/home'),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF6C35E8),
                                                borderRadius: BorderRadius.circular(20),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: const Color(0xFF6C35E8).withValues(alpha: 0.3),
                                                    blurRadius: 6,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ],
                                              ),
                                              child: Text(
                                                'Shop Now',
                                                style: GoogleFonts.poppins(
                                                  color: Colors.white,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Positioned(
                                      right: 12,
                                      bottom: 0,
                                      top: 0,
                                      child: Image.asset(
                                        bannerImages[bannerIndex],
                                        fit: BoxFit.contain,
                                        width: 130,
                                        errorBuilder: (ctx, err, stackTrace) {
                                          return Center(
                                            child: Icon(
                                              bannerIcons[bannerIndex],
                                              size: 80,
                                              color: isDark
                                                  ? Colors.white10
                                                  : Colors.black.withValues(alpha: 0.05),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),

                      // BANNER PAGE INDICATOR
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_bannerCount, (index) {
                          final isSelected = _currentBannerIndex == index;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: isSelected ? 16 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF6C35E8)
                                  : (isDark ? Colors.white30 : Colors.black12),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 24),

                      // POPULAR CATEGORIES ROW
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Popular Categories',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : AppColors.lightTextPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // HORIZONTAL SCROLL LIST
                      categoriesAsync.when(
                        data: (categories) {
                          final topCategories = categories.take(8).toList();
                          return SizedBox(
                            height: 96,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: topCategories.length,
                              itemBuilder: (ctx, i) {
                                final cat = topCategories[i];
                                final theme = _themes[cat.slug] ?? _fallbackThemes[i % _fallbackThemes.length];
                                final icon = _categoryIcons[cat.slug] ?? LucideIcons.tag;
                                final displayName = cat.name.split('-').first;

                                return GestureDetector(
                                  onTap: () {
                                    context.push('/category/${cat.slug}');
                                  },
                                  child: Container(
                                    width: 76,
                                    margin: const EdgeInsets.only(right: 12),
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 56,
                                          height: 56,
                                          decoration: BoxDecoration(
                                            color: theme.cardBackground(isDark: isDark),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: isDark
                                                  ? theme.accentColor.withValues(alpha: 0.2)
                                                  : Colors.transparent,
                                            ),
                                          ),
                                          child: Center(
                                            child: Icon(
                                              icon,
                                              size: 24,
                                              color: theme.accentColor,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          displayName.length > 10
                                              ? '${displayName.substring(0, 8)}..'
                                              : displayName[0].toUpperCase() + displayName.substring(1),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: isDark ? Colors.white : AppColors.lightTextPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                        loading: () => const SizedBox(
                          height: 96,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 20),

                      // SHOP BY CATEGORY GRID
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Shop by Category',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppColors.lightTextPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // GRID AREA
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: categoriesAsync.when(
                          data: (categories) {
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 1.15,
                              ),
                              itemCount: categories.length,
                              itemBuilder: (ctx, i) {
                                final cat = categories[i];
                                final theme = _themes[cat.slug] ?? _fallbackThemes[i % _fallbackThemes.length];
                                
                                final bgColor = theme.cardBackground(isDark: isDark);
                                
                                final iconColor = theme.accentColor;
                                final icon = _categoryIcons[cat.slug] ?? LucideIcons.tag;
                                final countStr = formatter.format(_getProductCount(cat.slug));

                                return GestureDetector(
                                  onTap: () {
                                    context.push('/category/${cat.slug}');
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: bgColor,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isDark
                                            ? iconColor.withValues(alpha: 0.15)
                                            : Colors.transparent,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Stack(
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  // Small square icon box
                                                  Container(
                                                    width: 32,
                                                    height: 32,
                                                    decoration: BoxDecoration(
                                                      color: isDark
                                                          ? iconColor.withValues(alpha: 0.12)
                                                          : Colors.white,
                                                      borderRadius: BorderRadius.circular(8),
                                                      border: Border.all(
                                                        color: iconColor.withValues(alpha: 0.25),
                                                        width: 1.2,
                                                      ),
                                                    ),
                                                    child: Center(
                                                      child: Icon(
                                                        icon,
                                                        size: 16,
                                                        color: iconColor,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Text(
                                                    cat.displayName,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: GoogleFonts.poppins(
                                                      fontWeight: FontWeight.w700,
                                                      fontSize: 13,
                                                      height: 1.2,
                                                      color: isDark ? Colors.white : AppColors.lightTextPrimary,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Expanded(
                                                    child: Text(
                                                      _getCategoryDescription(cat.slug),
                                                      maxLines: 2,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: 9.5,
                                                        fontWeight: FontWeight.w500,
                                                        color: isDark
                                                            ? AppColors.darkTextSecondary
                                                            : AppColors.lightTextSecondary,
                                                        height: 1.2,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  // Translucent Badge
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                                    decoration: BoxDecoration(
                                                      color: iconColor.withValues(alpha: 0.08),
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                    child: Text(
                                                      '$countStr Products',
                                                      style: GoogleFonts.poppins(
                                                        color: iconColor,
                                                        fontSize: 8.5,
                                                        fontWeight: FontWeight.w700,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        // Overlapping circular chevron button
                                        Positioned(
                                          bottom: 0,
                                          right: 0,
                                          child: Container(
                                            width: 22,
                                            height: 22,
                                            decoration: BoxDecoration(
                                              color: isDark ? AppColors.darkSurface : Colors.white,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: isDark ? AppColors.darkBorder : const Color(0xFFE5E7EB),
                                              ),
                                              boxShadow: isDark
                                                  ? []
                                                  : [
                                                      BoxShadow(
                                                        color: Colors.black.withValues(alpha: 0.05),
                                                        blurRadius: 4,
                                                        offset: const Offset(0, 1),
                                                      ),
                                                    ],
                                            ),
                                            child: Center(
                                              child: Icon(
                                                LucideIcons.chevronRight,
                                                size: 12,
                                                color: isDark ? Colors.white : Colors.black87,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                          loading: () => const Center(
                            child: Padding(
                              padding: EdgeInsets.all(40.0),
                              child: CircularProgressIndicator(),
                            ),
                          ),
                          error: (e, _) => Center(
                            child: Padding(
                              padding: const EdgeInsets.all(40.0),
                              child: Text('Failed to load categories: $e'),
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
      ),
    );
  }
}
