import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/app_error_view.dart';
import '../../../../features/wishlist/application/wishlist_provider.dart';
import '../../../../core/utils/wishlist_animation_helper.dart';
import '../../application/product_details_provider.dart';
import '../widgets/product_details_shimmer.dart';
import '../widgets/product_image_carousel.dart';
import '../widgets/quantity_action_bar.dart';
import '../widgets/rating_row.dart';
import '../../../../data/models/product_model.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final int productId;
  const ProductDetailsScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  final List<ProductReviewModel> _addedReviews = [];

  void _addReview(ProductReviewModel review) {
    setState(() {
      _addedReviews.add(review);
    });
  }

  // Calculate rating distribution breakdown based on original + added reviews
  List<double> _getBreakdown(List<ProductReviewModel> allReviews) {
    if (allReviews.isEmpty) {
      return [0.0, 0.0, 0.0, 0.0, 0.0];
    }
    final counts = List<int>.filled(5, 0);
    for (var r in allReviews) {
      final idx = (5 - r.rating).clamp(0, 4);
      counts[idx]++;
    }
    return counts.map((c) => c / allReviews.length).toList();
  }

  String _capitalize(String text) {
    if (text.isEmpty) {
      return '';
    }
    return text.split('-').map((word) {
      if (word.isEmpty) {
        return '';
      }
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailsProvider(widget.productId));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
          child: _CircularButton(
            icon: LucideIcons.chevronLeft,
            onTap: () => Navigator.of(context).pop(),
          ),
        ),
        actions: [
          productAsync.when(
            data: (product) => Consumer(
              builder: (context, ref, child) {
                final wishlist = ref.watch(wishlistProvider);
                final isFav = wishlist.isFavorite(product.id);
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Builder(
                    builder: (btnContext) => _CircularButton(
                      icon: isFav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      iconColor: isFav ? Colors.red : null,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        WishlistAnimationHelper.addToWishlistWithAnimation(
                          context: btnContext,
                          ref: ref,
                          product: product,
                          isFavorite: isFav,
                          toggleFavorite: () => ref
                              .read(wishlistProvider.notifier)
                              .toggleFavorite(product),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
            loading: () => const SizedBox(),
            error: (_, __) => const SizedBox(),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            child: _CircularButton(
              icon: LucideIcons.share2,
              onTap: () {
                HapticFeedback.lightImpact();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Link copied to clipboard'),
                    backgroundColor: AppColors.primary,
                    duration: Duration(seconds: 1),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: productAsync.when(
        data: (product) {
          // Combine original reviews and user-added reviews
          final allReviews = [...product.reviews, ..._addedReviews];
          
          // Re-compute average rating dynamically
          double avgRating = product.rating;
          if (_addedReviews.isNotEmpty) {
            double sum = product.rating * product.reviews.length;
            for (var r in _addedReviews) {
              sum += r.rating;
            }
            avgRating = sum / allReviews.length;
          }

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image carousel under the app bar
                      ProductImageCarousel(
                        images: product.images.isNotEmpty
                            ? product.images
                            : [product.thumbnail],
                        productId: product.id,
                        discountPercentage: product.discountPercentage,
                      ),

                      // Overlapping content sheet
                      Transform.translate(
                        offset: const Offset(0, -32),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkBackground
                                : const Color(0xFFFAFAFC),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(28),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black
                                    .withValues(alpha: isDark ? 0.2 : 0.06),
                                blurRadius: 20,
                                offset: const Offset(0, -4),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Center(
                                child: Container(
                                  width: 36,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.darkBorder
                                        : const Color(0xFFE5E7EB),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Category & stock badges
                              Row(
                                children: [
                                  _InfoChip(
                                    label: _capitalize(product.category),
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  _InfoChip(
                                    label: product.stockLabel,
                                    color: product.isInStock
                                        ? AppColors.success
                                        : AppColors.error,
                                    showDot: true,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),

                              // Title & brand
                              Text(
                                product.title,
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 22,
                                  height: 1.3,
                                  letterSpacing: -0.3,
                                  color: isDark
                                      ? Colors.white
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text.rich(
                                TextSpan(
                                  text: 'by ',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.lightTextSecondary,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: product.brand ?? 'Verified Brand',
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Rating
                              GestureDetector(
                                onTap: () => _showAllReviewsSheet(
                                  context,
                                  allReviews,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.darkSurface
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isDark
                                          ? AppColors.darkBorder
                                          : const Color(0xFFF0F0F5),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        color: AppColors.star,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        avgRating.toStringAsFixed(1),
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '(${allReviews.length} reviews)',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark
                                              ? AppColors.darkTextSecondary
                                              : AppColors.lightTextSecondary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        LucideIcons.chevronRight,
                                        size: 14,
                                        color: isDark
                                            ? AppColors.darkTextSecondary
                                            : AppColors.lightTextSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),

                              // Price block
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.primary
                                          .withValues(alpha: 0.08),
                                      AppColors.primaryLight
                                          .withValues(alpha: 0.04),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.12),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            CurrencyFormatter.format(
                                              product.price,
                                            ),
                                            style: GoogleFonts.poppins(
                                              fontSize: 28,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.primary,
                                              letterSpacing: -0.5,
                                              height: 1.1,
                                            ),
                                          ),
                                          if (product.discountPercentage >
                                              0) ...[
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                Text(
                                                  CurrencyFormatter.format(
                                                    product.originalPrice,
                                                  ),
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    color: isDark
                                                        ? AppColors
                                                            .darkTextSecondary
                                                        : AppColors
                                                            .lightTextSecondary,
                                                    decoration: TextDecoration
                                                        .lineThrough,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  'Save ${CurrencyFormatter.format(product.originalPrice - product.price)}',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColors.success,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    if (product.discountPercentage > 0)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.discountBg
                                              .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          '${product.discountPercentage.toStringAsFixed(0)}% OFF',
                                          style: const TextStyle(
                                            color: AppColors.discountBg,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 16),
                              const _SectionDivider(),
                              const SizedBox(height: 12),

                              // Trust grid
                              const _SectionTitle(title: 'Delivery & Returns'),
                              const SizedBox(height: 8),
                              _TrustGrid(
                                items: [
                                  _TrustData(
                                    icon: LucideIcons.truck,
                                    label: 'Shipping',
                                    value: product.shippingInformation ??
                                        '3-5 business days',
                                  ),
                                  _TrustData(
                                    icon: LucideIcons.shieldCheck,
                                    label: 'Warranty',
                                    value: product.warrantyInformation ??
                                        'No warranty',
                                  ),
                                  _TrustData(
                                    icon: LucideIcons.refreshCw,
                                    label: 'Returns',
                                    value: product.returnPolicy ??
                                        'No return policy',
                                  ),
                                  _TrustData(
                                    icon: LucideIcons.box,
                                    label: 'Min. Order',
                                    value:
                                        '${product.minimumOrderQuantity ?? 1}',
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),
                              const _SectionDivider(),
                              const SizedBox(height: 12),

                              _DescriptionCard(
                                description: product.description,
                              ),

                              const SizedBox(height: 16),
                              const _SectionDivider(),
                              const SizedBox(height: 12),

                              _ProductInformationCard(product: product),

                              const SizedBox(height: 16),
                              const _SectionDivider(),
                              const SizedBox(height: 12),

                              // Reviews
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _SectionTitle(
                                    title:
                                        'Reviews (${allReviews.length})',
                                  ),
                                  GestureDetector(
                                    onTap: () => _showAllReviewsSheet(
                                      context,
                                      allReviews,
                                    ),
                                    child: const Row(
                                      children: [
                                        Text(
                                          'See all',
                                          style: TextStyle(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        SizedBox(width: 2),
                                        Icon(
                                          LucideIcons.chevronRight,
                                          size: 14,
                                          color: AppColors.primary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _RatingBreakdownChart(
                                rating: avgRating,
                                totalReviews: allReviews.length,
                                distribution: _getBreakdown(allReviews),
                              ),
                              if (allReviews.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                _FeaturedReviewTile(
                                  review: allReviews.first,
                                ),
                              ],
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  icon: const Icon(
                                    LucideIcons.pencil,
                                    size: 15,
                                  ),
                                  label: const Text('Write a Review'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    side: BorderSide(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.35),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: () =>
                                      _openWriteReviewSheet(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    ],
                  ),
                ),
              ),

              // Sticky Action Bar (stepper + Add/Buy actions)
              QuantityActionBar(product: product),
            ],
          );
        },
        loading: () => const ProductDetailsShimmer(),
        error: (e, _) => Scaffold(
          body: AppErrorView(
            message: e.toString(),
            onRetry: () => ref.invalidate(productDetailsProvider(widget.productId)),
          ),
        ),
      ),
    );
  }

  void _openWriteReviewSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _WriteReviewSheet(
        onSubmitted: (review) {
          _addReview(review);
        },
      ),
    );
  }

  void _showAllReviewsSheet(BuildContext context, List<ProductReviewModel> reviews) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AllReviewsSheet(reviews: reviews),
    );
  }
}

// Section helpers

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontWeight: FontWeight.w700,
        fontSize: 16,
        letterSpacing: -0.2,
      ),
    );
  }
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Divider(
      height: 1,
      thickness: 1,
      color: isDark ? AppColors.darkBorder : const Color(0xFFF0F0F5),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool showDot;

  const _InfoChip({
    required this.label,
    required this.color,
    this.showDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustData {
  final IconData icon;
  final String label;
  final String value;

  const _TrustData({
    required this.icon,
    required this.label,
    required this.value,
  });
}

class _TrustGrid extends StatelessWidget {
  final List<_TrustData> items;
  const _TrustGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _TrustTile(item: items[0])),
            const SizedBox(width: 10),
            Expanded(child: _TrustTile(item: items[1])),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _TrustTile(item: items[2])),
            const SizedBox(width: 10),
            Expanded(child: _TrustTile(item: items[3])),
          ],
        ),
      ],
    );
  }
}

class _TrustTile extends StatelessWidget {
  final _TrustData item;
  const _TrustTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : const Color(0xFFF0F0F5),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(item.icon, size: 15, color: AppColors.primary),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Circular app bar icon button

class _CircularButton extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final VoidCallback onTap;

  const _CircularButton({required this.icon, this.iconColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: isDark ? AppColors.darkBorder : const Color(0xFFE5E7EB),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 18,
          color: iconColor ?? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
        ),
      ),
    );
  }
}

// Expandable description

class _DescriptionCard extends StatefulWidget {
  final String description;
  const _DescriptionCard({required this.description});

  @override
  State<_DescriptionCard> createState() => _DescriptionCardState();
}

class _DescriptionCardState extends State<_DescriptionCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(title: 'Description'),
        const SizedBox(height: 8),
        Text(
          widget.description,
          maxLines: _isExpanded ? null : 3,
          overflow: _isExpanded ? null : TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            height: 1.65,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            setState(() => _isExpanded = !_isExpanded);
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isExpanded ? 'Show less' : 'Read more',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                _isExpanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                size: 14,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Product specifications card

class _ProductInformationCard extends StatelessWidget {
  final ProductModel product;
  const _ProductInformationCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(title: 'Specifications'),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : const Color(0xFFF0F0F5),
            ),
          ),
          child: Column(
            children: [
              _SpecRow(label: 'SKU', value: product.sku ?? 'N/A'),
              Divider(
                height: 1,
                color: isDark ? AppColors.darkBorder : const Color(0xFFF0F0F5),
              ),
              _SpecRow(
                label: 'Weight',
                value:
                    product.weight != null ? '${product.weight} kg' : 'N/A',
              ),
              if (product.dimensions != null) ...[
                Divider(
                  height: 1,
                  color:
                      isDark ? AppColors.darkBorder : const Color(0xFFF0F0F5),
                ),
                _SpecRow(
                  label: 'Dimensions',
                  value:
                      '${product.dimensions!.width} x ${product.dimensions!.height} x ${product.dimensions!.depth} cm',
                ),
              ],
              Divider(
                height: 1,
                color: isDark ? AppColors.darkBorder : const Color(0xFFF0F0F5),
              ),
              _SpecRow(
                label: 'Stock',
                value: '${product.stock} units',
              ),
              Divider(
                height: 1,
                color: isDark ? AppColors.darkBorder : const Color(0xFFF0F0F5),
              ),
              _SpecRow(
                label: 'Min. Order',
                value: '${product.minimumOrderQuantity ?? 1}',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SpecRow extends StatelessWidget {
  final String label;
  final String value;

  const _SpecRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// Rating breakdown chart

class _RatingBreakdownChart extends StatelessWidget {
  final double rating;
  final int totalReviews;
  final List<double> distribution; // 5 columns, index 0 is 5-star

  const _RatingBreakdownChart({
    required this.rating,
    required this.totalReviews,
    required this.distribution,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        // Average Block
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                rating.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : AppColors.lightTextPrimary,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 4),
              RatingRow(rating: rating),
              const SizedBox(height: 6),
              Text(
                'Based on $totalReviews ratings',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.5,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        // Divider
        Container(
          height: 86,
          width: 1.5,
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        const SizedBox(width: 16),
        // Bars
        Expanded(
          flex: 3,
          child: Column(
            children: List.generate(5, (index) {
              final starNum = 5 - index;
              final pct = distribution[index];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 1.5),
                child: Row(
                  children: [
                    Text(
                      '$starNum',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.star_rounded, size: 10, color: AppColors.star),
                    const SizedBox(width: 6),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: pct,
                          minHeight: 5,
                          backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.star),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 28,
                      child: Text(
                        '${(pct * 100).toStringAsFixed(0)}%',
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontSize: 10,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

// Featured review tile

class _FeaturedReviewTile extends StatelessWidget {
  final ProductReviewModel review;
  const _FeaturedReviewTile({required this.review});

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty || parts[0].isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  String _formatDate(String isoString) {
    try {
      final date = DateTime.parse(isoString);
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    } catch (_) {
      return isoString.split('T')[0];
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final initials = _getInitials(review.reviewerName);
    final dateStr = _formatDate(review.date);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : const Color(0xFFF0F0F5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: isDark ? Colors.grey[800] : Colors.grey[300],
                child: Text(
                  initials,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          review.reviewerName,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Verified Buyer',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                dateStr,
                style: TextStyle(
                  fontSize: 10,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(5, (i) => Icon(
              Icons.star_rounded,
              size: 14,
              color: i < review.rating ? AppColors.star : Colors.grey[300],
            )),
          ),
          const SizedBox(height: 8),
          Text(
            review.comment,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// Review list item

class _ReviewTile extends StatefulWidget {
  final ProductReviewModel review;
  const _ReviewTile({required this.review});

  @override
  State<_ReviewTile> createState() => _ReviewTileState();
}

class _ReviewTileState extends State<_ReviewTile> {
  int _helpfulVotes = 0;
  bool _hasVoted = false;

  @override
  void initState() {
    super.initState();
    _helpfulVotes = (widget.review.comment.length * 3) % 19 + 1;
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty || parts[0].isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  String _formatDate(String isoString) {
    try {
      final date = DateTime.parse(isoString);
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    } catch (_) {
      return isoString.split('T')[0];
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final initials = _getInitials(widget.review.reviewerName);
    final dateStr = _formatDate(widget.review.date);

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.02) : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          widget.review.reviewerName,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.check, size: 8, color: AppColors.success),
                              SizedBox(width: 2),
                              Text(
                                'Verified',
                                style: TextStyle(color: AppColors.success, fontSize: 8, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        ...List.generate(5, (i) => Icon(
                          Icons.star_rounded,
                          size: 12,
                          color: i < widget.review.rating ? AppColors.star : Colors.grey[300],
                        )),
                        const SizedBox(width: 8),
                        Text(
                          dateStr,
                          style: TextStyle(
                            fontSize: 10,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            widget.review.comment,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 12),

          // Helpful vote
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() {
                if (_hasVoted) {
                  _helpfulVotes--;
                  _hasVoted = false;
                } else {
                  _helpfulVotes++;
                  _hasVoted = true;
                }
              });
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _hasVoted ? Icons.thumb_up_rounded : Icons.thumb_up_alt_outlined,
                  size: 13,
                  color: _hasVoted ? AppColors.primary : (isDark ? Colors.white60 : Colors.black54),
                ),
                const SizedBox(width: 6),
                Text(
                  'Helpful ($_helpfulVotes)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: _hasVoted ? FontWeight.w800 : FontWeight.w600,
                    color: _hasVoted ? AppColors.primary : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// All reviews sheet

class _AllReviewsSheet extends StatelessWidget {
  final List<ProductReviewModel> reviews;
  const _AllReviewsSheet({required this.reviews});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.black12,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'All Customer Reviews (${reviews.length})',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: reviews.length,
              itemBuilder: (ctx, i) => _ReviewTile(review: reviews[i]),
            ),
          ),
        ],
      ),
    );
  }
}

// Write review sheet

class _WriteReviewSheet extends StatefulWidget {
  final Function(ProductReviewModel) onSubmitted;
  const _WriteReviewSheet({required this.onSubmitted});

  @override
  State<_WriteReviewSheet> createState() => _WriteReviewSheetState();
}

class _WriteReviewSheetState extends State<_WriteReviewSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _commentController = TextEditingController();
  
  int _selectedStars = 5;
  bool _submitted = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final padding = MediaQuery.of(context).viewInsets;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, padding.bottom + 20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: _submitted
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 32),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(LucideIcons.checkCircle, color: AppColors.success, size: 36),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Review Submitted!',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  'Thank you! Your feedback has been published.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[500], fontSize: 13),
                ),
                const SizedBox(height: 32),
              ],
            )
          : SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white24 : Colors.black12,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    const Text(
                      'Write a Review',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                    ),
                    const SizedBox(height: 18),

                    const Text(
                      'Tap to Rate Product',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: List.generate(5, (index) {
                        final starValue = index + 1;
                        final filled = starValue <= _selectedStars;
                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            setState(() => _selectedStars = starValue);
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Icon(
                              Icons.star_rounded,
                              size: 32,
                              color: filled ? AppColors.star : Colors.grey[300],
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Your Name',
                        hintText: 'Your name',
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Please enter your name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Your Email Address',
                        hintText: 'Email address',
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!v.contains('@') || !v.contains('.')) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _commentController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Your Review Comment',
                        hintText: 'Describe your experience with this product...',
                        alignLabelWithHint: true,
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Please write your review comments';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: _submit,
                        child: const Text(
                          'Submit Review',
                          style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      HapticFeedback.heavyImpact();
      final review = ProductReviewModel(
        rating: _selectedStars,
        comment: _commentController.text,
        date: DateTime.now().toIso8601String(),
        reviewerName: _nameController.text,
        reviewerEmail: _emailController.text,
      );
      widget.onSubmitted(review);
      setState(() {
        _submitted = true;
      });
      Future.delayed(const Duration(milliseconds: 1400), () {
        if (mounted) {
          Navigator.pop(context);
        }
      });
    }
  }
}
