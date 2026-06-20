import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/product_model.dart';
import '../../shared/widgets/bottom_nav_bar.dart';
import 'wishlist_animation_timing.dart';

class WishlistAnimationHelper {
  WishlistAnimationHelper._();

  static void addToWishlistWithAnimation({
    required BuildContext context,
    required WidgetRef ref,
    required ProductModel product,
    required bool isFavorite,
    required VoidCallback toggleFavorite,
  }) {
    if (isFavorite) {
      toggleFavorite();
      return;
    }

    final favoritesRenderBox =
        AppShell.favoritesKey.currentContext?.findRenderObject() as RenderBox?;
    final buttonRenderBox = context.findRenderObject() as RenderBox?;

    if (favoritesRenderBox != null && buttonRenderBox != null) {
      final startPos = buttonRenderBox.localToGlobal(
        Offset(
          buttonRenderBox.size.width / 2,
          buttonRenderBox.size.height / 2,
        ),
      );
      final endPos = favoritesRenderBox.localToGlobal(
        Offset(
          favoritesRenderBox.size.width / 2,
          favoritesRenderBox.size.height / 2,
        ),
      );

      animateHeart(
        context,
        startPos,
        endPos,
        onLanding: () {
          ref.read(favoritesBounceProvider.notifier).triggerLanding();
        },
      );
    } else {
      ref.read(favoritesBounceProvider.notifier).triggerLanding();
    }

    toggleFavorite();
  }

  static void animateHeart(
    BuildContext context,
    Offset startPosition,
    Offset endPosition, {
    VoidCallback? onLanding,
    VoidCallback? onComplete,
  }) {
    final overlayState = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => _FlyingHeart(
        startPosition: startPosition,
        endPosition: endPosition,
        onLanding: onLanding,
        onAnimationEnd: () {
          overlayEntry.remove();
          onComplete?.call();
        },
      ),
    );

    overlayState.insert(overlayEntry);
  }
}

class _FlyingHeart extends StatefulWidget {
  final Offset startPosition;
  final Offset endPosition;
  final VoidCallback? onLanding;
  final VoidCallback onAnimationEnd;

  const _FlyingHeart({
    required this.startPosition,
    required this.endPosition,
    this.onLanding,
    required this.onAnimationEnd,
  });

  @override
  State<_FlyingHeart> createState() => _FlyingHeartState();
}

class _FlyingHeartState extends State<_FlyingHeart> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _landingTriggered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: WishlistAnimationTiming.flightDuration,
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );

    _controller.addListener(_handleFlightProgress);

    _controller.forward().then((_) {
      widget.onAnimationEnd();
    });
  }

  void _handleFlightProgress() {
    if (_landingTriggered) return;
    if (_animation.value < WishlistAnimationTiming.landingTriggerT) return;

    _landingTriggered = true;
    widget.onLanding?.call();
  }

  @override
  void dispose() {
    _controller.removeListener(_handleFlightProgress);
    _controller.dispose();
    super.dispose();
  }

  double _heartScale(double t) {
    const landingT = WishlistAnimationTiming.landingTriggerT;
    const landingScale = WishlistAnimationTiming.landingHeartScale;

    if (t < 0.2) {
      return 1.0 + (t / 0.2) * 0.55;
    }
    if (t < landingT) {
      final local = (t - 0.2) / (landingT - 0.2);
      return 1.55 - local * (1.55 - landingScale);
    }
    final fade = (t - landingT) / (1.0 - landingT);
    return landingScale * (1.0 - fade * 0.35);
  }

  double _heartOpacity(double t) {
    if (t < WishlistAnimationTiming.landingTriggerT) return 1.0;
    final fade = (t - WishlistAnimationTiming.landingTriggerT) /
        (1.0 - WishlistAnimationTiming.landingTriggerT);
    return 1.0 - fade;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final t = _animation.value;

        final p0 = widget.startPosition;
        final p2 = widget.endPosition;
        
        // Quad Bezier control point: arch up by 120 pixels and shift horizontal center
        final p1 = Offset(
          p0.dx + (p2.dx - p0.dx) * 0.4, 
          min(p0.dy, p2.dy) - 120,
        );

        // Bezier interpolation formula
        final x = pow(1 - t, 2) * p0.dx + 2 * (1 - t) * t * p1.dx + pow(t, 2) * p2.dx;
        final y = pow(1 - t, 2) * p0.dy + 2 * (1 - t) * t * p1.dy + pow(t, 2) * p2.dy;

        // Scale shrinks to nav icon size on landing, then dissolves into the pop.
        final scale = _heartScale(t);
        final opacity = _heartOpacity(t);

        return Positioned(
          left: x - 14,
          top: y - 14,
          child: IgnorePointer(
            child: Opacity(
              opacity: opacity.clamp(0.0, 1.0),
              child: Transform.scale(
                scale: scale,
                child: const Icon(
                  Icons.favorite_rounded,
                  color: Colors.red,
                  size: 28,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
