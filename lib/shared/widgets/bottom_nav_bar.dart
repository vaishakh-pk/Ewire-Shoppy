import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../features/cart/application/cart_provider.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/wishlist_animation_timing.dart';

final favoritesBounceProvider =
    StateNotifierProvider<FavoritesNavAnimationNotifier, int>(
  (ref) => FavoritesNavAnimationNotifier(),
);

class FavoritesNavAnimationNotifier extends StateNotifier<int> {
  FavoritesNavAnimationNotifier() : super(0);

  void triggerLanding() => state++;
}

class AppShell extends ConsumerWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  static final favoritesKey = GlobalKey();

  static const _tabs = [
    _NavTab(icon: LucideIcons.home, label: 'Home', path: '/home'),
    _NavTab(icon: LucideIcons.compass, label: 'Discover', path: '/categories'),
    _NavTab(icon: LucideIcons.shoppingCart, label: 'Cart', path: '/cart'),
    _NavTab(icon: LucideIcons.heart, label: 'Favorites', path: '/favorites'),
    _NavTab(icon: LucideIcons.user, label: 'Profile', path: '/profile'),
  ];

  int _locationToIndex(String location) {
    if (location.startsWith('/categories')) return 1;
    if (location.startsWith('/cart')) return 2;
    if (location.startsWith('/favorites')) return 3;
    if (location.startsWith('/profile') || location.startsWith('/settings')) {
      return 4;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.toString();
    final currentIndex = _locationToIndex(location);
    final cartCount = ref.watch(cartProvider).cartCount;

    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: context.surfaceColor,
          border: Border(
            top: BorderSide(
              color: context.adaptiveColor(
                const Color(0xFFF1F1F5),
                AppColors.darkBorder,
              ),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(_tabs.length, (i) {
                  final tab = _tabs[i];
                  final isSelected = i == currentIndex;
                  final isCart = tab.path == '/cart';
                  final isFavorites = tab.path == '/favorites';

                  if (isFavorites) {
                    return _FavoritesNavItem(
                      key: AppShell.favoritesKey,
                      tab: tab,
                      isSelected: isSelected,
                      onTap: () => context.go(tab.path),
                    );
                  }

                  return _NavItem(
                    tab: tab,
                    isSelected: isSelected,
                    badge: isCart && cartCount > 0 ? cartCount : null,
                    onTap: () => context.go(tab.path),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab {
  final IconData icon;
  final String label;
  final String path;
  const _NavTab({required this.icon, required this.label, required this.path});
}

class _FavoritesNavItem extends ConsumerStatefulWidget {
  final _NavTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  const _FavoritesNavItem({
    super.key,
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  @override
  ConsumerState<_FavoritesNavItem> createState() => _FavoritesNavItemState();
}

class _FavoritesNavItemState extends ConsumerState<_FavoritesNavItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _redAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: WishlistAnimationTiming.navReactionDuration,
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.45)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 28,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.45, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 72,
      ),
    ]).animate(_controller);

    _redAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 18,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 22,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 60,
      ),
    ]).animate(_controller);
  }

  void _playLandingAnimation() {
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(favoritesBounceProvider, (previous, next) {
      if (next > 0 && next != previous) {
        _playLandingAnimation();
      }
    });

    final activeColor = context.adaptiveColor(
      AppColors.primary,
      AppColors.primaryLight,
    );
    final inactiveColor = context.textSecondary;
    final normalIconColor =
        widget.isSelected ? activeColor : inactiveColor;

    return Expanded(
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final scale = _scaleAnimation.value;
            final redBlend = _redAnimation.value;
            final iconColor =
                Color.lerp(normalIconColor, Colors.red, redBlend)!;
            final useFilledHeart = redBlend > 0.2;

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                SizedBox(
                  height: 34,
                  child: OverflowBox(
                    maxHeight: 40,
                    child: Center(
                      child: Transform.scale(
                        scale: scale,
                        child: Icon(
                          useFilledHeart
                              ? Icons.favorite_rounded
                              : widget.tab.icon,
                          size: 22,
                          color: iconColor,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.tab.label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight:
                        widget.isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: normalIconColor,
                  ),
                ),
                const SizedBox(height: 2),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: widget.isSelected ? 12 : 0,
                  height: 2,
                  decoration: BoxDecoration(
                    color: activeColor,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
                const Spacer(flex: 1),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final _NavTab tab;
  final bool isSelected;
  final int? badge;
  final VoidCallback onTap;

  const _NavItem({
    required this.tab,
    required this.isSelected,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = context.adaptiveColor(
      AppColors.primary,
      AppColors.primaryLight,
    );
    final inactiveColor = context.textSecondary;
    final iconColor = isSelected ? activeColor : inactiveColor;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 2),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(tab.icon, size: 22, color: iconColor),
                if (badge != null)
                  Positioned(
                    top: -4,
                    right: -8,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                      constraints:
                          const BoxConstraints(minWidth: 16, minHeight: 16),
                      child: Text(
                        badge! > 99 ? '99+' : badge.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              tab.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: iconColor,
              ),
            ),
            const SizedBox(height: 2),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: isSelected ? 12 : 0,
              height: 2,
              decoration: BoxDecoration(
                color: activeColor,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            const Spacer(flex: 1),
          ],
        ),
      ),
    );
  }
}
