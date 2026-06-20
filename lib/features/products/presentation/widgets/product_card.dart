import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/wishlist_animation_helper.dart';
import '../../../../data/models/product_model.dart';
import '../../../../features/cart/application/cart_provider.dart';
import '../../../../features/wishlist/application/wishlist_provider.dart';
import '../../../../shared/widgets/price_text.dart';

class ProductCard extends ConsumerWidget {
  final ProductModel product;
  final bool isHorizontal;

  const ProductCard({
    super.key,
    required this.product,
    this.isHorizontal = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartProvider);
    final isInCart = cartState.isInCart(product.id);
    final qty = cartState.getQuantity(product.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final imageWidget = Stack(
      children: [
        Hero(
          tag: 'product_${product.id}',
          child: Container(
            height: isHorizontal ? 150 : double.infinity,
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkBackground : const Color(0xFFF5F5F7),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(19),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: CachedNetworkImage(
                imageUrl: product.thumbnail,
                fit: BoxFit.contain,
                placeholder: (context, url) => const SizedBox(),
                errorWidget: (context, url, error) => const Icon(
                  Icons.image_not_supported_outlined,
                  size: 30,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
        ),

        // Discount badge
        if (product.discountPercentage > 0)
          Positioned(
            top: 10,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFF5E5E),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '-${product.discountPercentage.toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),

        // Wishlist button
        Positioned(
          top: 10,
          right: 10,
          child: _WishlistButton(product: product),
        ),
      ],
    );

    return GestureDetector(
      onTap: () => context.push('/product/${product.id}'),
      child: Container(
        width: isHorizontal ? 180 : null,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isHorizontal)
              imageWidget
            else
              Expanded(child: imageWidget),

            // Product Details Section
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  
                  // Rating Row
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: AppColors.star,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        product.rating.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '(${(product.id.abs() * 17 + 45) % 250 + 15})',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Price and Add to Cart Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: PriceText(
                          price: product.price,
                          originalPrice: product.originalPrice,
                          fontSize: 13,
                        ),
                      ),
                      
                      // Custom Stepper or Add button
                      if (isInCart)
                        _CompactQuantityStepper(
                          quantity: qty,
                          onDecrease: () {
                            HapticFeedback.lightImpact();
                            ref
                                .read(cartProvider.notifier)
                                .decreaseQuantity(product.id);
                          },
                          onIncrease: () {
                            HapticFeedback.lightImpact();
                            ref
                                .read(cartProvider.notifier)
                                .increaseQuantity(product.id);
                          },
                        )
                      else
                        _CompactAddButton(
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            ref.read(cartProvider.notifier).addToCart(product);
                            ScaffoldMessenger.of(context)
                              ..clearSnackBars()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text('${product.title} added to cart'),
                                  backgroundColor: AppColors.success,
                                  duration: const Duration(seconds: 2),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              );
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WishlistButton extends ConsumerWidget {
  final ProductModel product;
  const _WishlistButton({required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(wishlistProvider);
    final isFav = wishlist.isFavorite(product.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        WishlistAnimationHelper.addToWishlistWithAnimation(
          context: context,
          ref: ref,
          product: product,
          isFavorite: isFav,
          toggleFavorite: () =>
              ref.read(wishlistProvider.notifier).toggleFavorite(product),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isFav
              ? const Color(0xFFFFECEC)
              : (isDark ? AppColors.darkSurface : Colors.white),
          shape: BoxShape.circle,
          border: Border.all(
            color: isFav ? Colors.transparent : (isDark ? AppColors.darkBorder : Colors.transparent),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          size: 16,
          color: isFav ? Colors.red : (isDark ? Colors.grey[400] : Colors.grey[600]),
        ),
      ),
    );
  }
}

class _CompactAddButton extends StatelessWidget {
  final VoidCallback onTap;
  const _CompactAddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isDark ? AppColors.primaryLight : AppColors.primary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.2),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(
          LucideIcons.plus,
          size: 16,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _CompactQuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const _CompactQuantityStepper({
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.primaryLight : AppColors.primary;
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        border: Border.all(color: primaryColor, width: 1.5),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onDecrease,
            child: Container(
              width: 32,
              alignment: Alignment.center,
              child: Icon(LucideIcons.minus, size: 14, color: primaryColor),
            ),
          ),
          Text(
            '$quantity',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: primaryColor,
            ),
          ),
          GestureDetector(
            onTap: onIncrease,
            child: Container(
              width: 32,
              alignment: Alignment.center,
              child: Icon(LucideIcons.plus, size: 14, color: primaryColor),
            ),
          ),
        ],
      ),
    );
  }
}
