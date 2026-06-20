import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';

class PromoBannerCarousel extends StatefulWidget {
  const PromoBannerCarousel({super.key});

  @override
  State<PromoBannerCarousel> createState() => _PromoBannerCarouselState();
}

class _PromoBannerCarouselState extends State<PromoBannerCarousel>
    with SingleTickerProviderStateMixin {
  static const int _initialPage = 9999; // start aligned for infinite carousel looping

  late final PageController _pageController;
  late final AnimationController _animationController;
  int _currentPage = 0;

  final List<String> _slides = [
    'assets/images/beauty_essentials.jpg',
    'assets/images/kitchen_appliances.jpg',
    'assets/images/home_decor.jpg',
  ];

  final List<String> _categorySlugs = [
    'beauty',
    'kitchen-accessories',
    'home-decoration',
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _initialPage);
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (_pageController.hasClients) {
          _pageController.nextPage(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOutCubic,
          );
        }
      }
    });

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              final realIndex = index % _slides.length;
              if (realIndex != _currentPage) {
                setState(() => _currentPage = realIndex);
                _animationController.reset();
                _animationController.forward();
              }
            },
            itemBuilder: (context, index) {
              final slideIndex = index % _slides.length;
              final slide = _slides[slideIndex];
              final slug = _categorySlugs[slideIndex];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GestureDetector(
                  onTap: () {
                    context.push('/category/$slug');
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12), // Less rounded, was 24
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(
                      slide,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // Dynamic Fill Dots Indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_slides.length, (index) {
            final isSelected = index == _currentPage;
            if (isSelected) {
              // Active Pill with fill progress bar animation
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: 18,
                height: 6,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white12 : Colors.black.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(3),
                ),
                clipBehavior: Clip.antiAlias,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return Container(
                        width: 18 * _animationController.value,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.primaryLight : AppColors.primary,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    },
                  ),
                ),
              );
            } else {
              // Inactive Pill
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white30 : Colors.black12,
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }
          }),
        ),
      ],
    );
  }
}
