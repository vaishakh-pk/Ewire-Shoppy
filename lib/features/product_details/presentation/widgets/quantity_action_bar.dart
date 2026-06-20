import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/product_model.dart';
import '../../../../features/cart/application/cart_provider.dart';

class QuantityActionBar extends ConsumerWidget {
  final ProductModel product;

  const QuantityActionBar({super.key, required this.product});

  void _showAddedFeedback(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                LucideIcons.checkCircle2,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Added to your cart',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 88),
        ),
      );
  }

  void _removeWithUndo(
    BuildContext context,
    WidgetRef ref, {
    required int removedQty,
  }) {
    ref.read(cartProvider.notifier).removeFromCart(product.id);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            removedQty > 1
                ? '$removedQty items removed'
                : 'Item removed from cart',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
          ),
          action: SnackBarAction(
            label: 'Undo',
            textColor: Colors.white,
            onPressed: () {
              ref
                  .read(cartProvider.notifier)
                  .addToCart(product, quantity: removedQty);
            },
          ),
          backgroundColor: const Color(0xFF374151),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 88),
          duration: const Duration(seconds: 4),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartProvider);
    final isInCart = cartState.isInCart(product.id);
    final cartQty = cartState.getQuantity(product.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE8E8F0);
    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final primaryColor = isDark ? AppColors.primaryLight : AppColors.primary;
    final canPurchase = product.isInStock;
    final atMaxQty = isInCart && cartQty >= product.stock;

    final displayQty = isInCart ? cartQty : 1;
    final totalPrice = product.price * displayQty;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
      decoration: BoxDecoration(
        color: surfaceColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, -8),
          ),
        ],
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: Text(
                      CurrencyFormatter.format(totalPrice),
                      key: ValueKey(totalPrice),
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: primaryColor,
                        height: 1.05,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: isInCart
                        ? Row(
                            key: const ValueKey('in_cart'),
                            children: [
                              Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: AppColors.success.withValues(
                                    alpha: 0.15,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  LucideIcons.check,
                                  size: 11,
                                  color: AppColors.success,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                cartQty == 1
                                    ? '1 item in cart'
                                    : '$cartQty items in cart',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            canPurchase
                                ? '${CurrencyFormatter.format(product.price)} each'
                                : product.stockLabel,
                            key: const ValueKey('not_in_cart'),
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: canPurchase
                                  ? (isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.lightTextSecondary)
                                  : AppColors.error,
                            ),
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              flex: 6,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                switchInCurve: Curves.easeOutBack,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(
                        begin: 0.96,
                        end: 1,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: !canPurchase
                    ? _DisabledActionButton(
                        key: const ValueKey('disabled'),
                        label: 'Out of Stock',
                      )
                    : !isInCart
                    ? _PrimaryAddButton(
                        key: const ValueKey('add'),
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          ref.read(cartProvider.notifier).addToCart(product);
                          _showAddedFeedback(context);
                        },
                      )
                    : _CartQuantityStepper(
                        key: ValueKey('stepper_$cartQty'),
                        quantity: cartQty,
                        maxQuantity: product.stock,
                        atMaxQty: atMaxQty,
                        onDecrease: () {
                          HapticFeedback.lightImpact();
                          if (cartQty <= 1) {
                            _removeWithUndo(context, ref, removedQty: 1);
                          } else {
                            ref
                                .read(cartProvider.notifier)
                                .decreaseQuantity(product.id);
                          }
                        },
                        onIncrease: () {
                          if (atMaxQty) return;
                          HapticFeedback.lightImpact();
                          ref
                              .read(cartProvider.notifier)
                              .increaseQuantity(product.id);
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryAddButton extends StatelessWidget {
  final VoidCallback onTap;

  const _PrimaryAddButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: isDark ? AppColors.primaryLight : AppColors.primary,
      borderRadius: BorderRadius.circular(14),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.28),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                LucideIcons.shoppingBag,
                size: 18,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Text(
                'Add to Cart',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DisabledActionButton extends StatelessWidget {
  final String label;

  const _DisabledActionButton({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : const Color(0xFFE5E7EB),
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: isDark ? AppColors.darkTextHint : AppColors.lightTextHint,
        ),
      ),
    );
  }
}

class _CartQuantityStepper extends StatelessWidget {
  final int quantity;
  final int maxQuantity;
  final bool atMaxQty;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const _CartQuantityStepper({
    super.key,
    required this.quantity,
    required this.maxQuantity,
    required this.atMaxQty,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.primaryLight : AppColors.primary;
    final isLastItem = quantity <= 1;

    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: isDark ? 0.12 : 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: primaryColor.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          _StepperTapTarget(
            tooltip: isLastItem ? 'Remove from cart' : 'Decrease quantity',
            onTap: onDecrease,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 46,
              height: double.infinity,
              decoration: BoxDecoration(
                color: isLastItem
                    ? AppColors.error.withValues(alpha: 0.08)
                    : Colors.transparent,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(13),
                ),
              ),
              child: Icon(
                isLastItem ? LucideIcons.trash2 : LucideIcons.minus,
                size: 17,
                color: isLastItem ? AppColors.error : primaryColor,
              ),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Qty',
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, animation) {
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.35),
                        end: Offset.zero,
                      ).animate(animation),
                      child: FadeTransition(opacity: animation, child: child),
                    );
                  },
                  child: Text(
                    '$quantity',
                    key: ValueKey(quantity),
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                      height: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _StepperTapTarget(
            tooltip: atMaxQty ? 'Maximum available' : 'Increase quantity',
            onTap: atMaxQty ? null : onIncrease,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 46,
              height: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.horizontal(
                  right: Radius.circular(13),
                ),
              ),
              child: Icon(
                LucideIcons.plus,
                size: 17,
                color: atMaxQty
                    ? (isDark
                          ? AppColors.darkTextHint
                          : AppColors.lightTextHint)
                    : primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepperTapTarget extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final String tooltip;

  const _StepperTapTarget({
    required this.child,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: child,
        ),
      ),
    );
  }
}
