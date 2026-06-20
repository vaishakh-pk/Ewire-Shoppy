import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/theme/app_colors.dart';

class ProductDetailsShimmer extends StatelessWidget {
  const ProductDetailsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor =
        isDark ? AppColors.shimmerBaseDark : AppColors.shimmerBase;
    final highlightColor =
        isDark ? AppColors.shimmerHighlightDark : AppColors.shimmerHighlight;
    final sheetBg =
        isDark ? AppColors.darkBackground : const Color(0xFFFAFAFC);
    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor =
        isDark ? AppColors.darkBorder : const Color(0xFFF0F0F5);
    final mutedText =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    Widget shimmerChild(Widget child) {
      return Shimmer.fromColors(
        baseColor: baseColor,
        highlightColor: highlightColor,
        child: child,
      );
    }

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              children: [
                Container(
                  height: 388,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: isDark
                          ? [AppColors.darkBackground, AppColors.darkSurface]
                          : [
                              const Color(0xFFF8F6FF),
                              const Color(0xFFF0EBFF),
                            ],
                    ),
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -32),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: sheetBg,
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
                                color: borderColor,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Badges — shimmer chips only
                          shimmerChild(
                            Row(
                              children: const [
                                _ShimmerLine(width: 72, height: 26, radius: 8),
                                SizedBox(width: 8),
                                _ShimmerLine(width: 80, height: 26, radius: 8),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Title & brand lines
                          shimmerChild(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                _ShimmerLine(
                                  width: double.infinity,
                                  height: 20,
                                  radius: 4,
                                ),
                                SizedBox(height: 8),
                                _ShimmerLine(width: 200, height: 20, radius: 4),
                                SizedBox(height: 10),
                                _ShimmerLine(width: 120, height: 14, radius: 4),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Rating pill shell + shimmer content
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: surfaceColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: borderColor),
                            ),
                            child: shimmerChild(
                              const _ShimmerLine(width: 130, height: 14, radius: 4),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Price card shell + shimmer price lines
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primary.withValues(alpha: 0.08),
                                  AppColors.primaryLight.withValues(alpha: 0.04),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.primary.withValues(alpha: 0.12),
                              ),
                            ),
                            child: shimmerChild(
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  _ShimmerLine(width: 140, height: 28, radius: 6),
                                  SizedBox(height: 8),
                                  _ShimmerLine(width: 180, height: 14, radius: 4),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),
                          Divider(height: 1, color: borderColor),
                          const SizedBox(height: 16),

                          Text(
                            'Delivery & Returns',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _TrustGridPlaceholder(
                            surfaceColor: surfaceColor,
                            borderColor: borderColor,
                            shimmer: shimmerChild,
                          ),

                          const SizedBox(height: 24),
                          Divider(height: 1, color: borderColor),
                          const SizedBox(height: 16),

                          Text(
                            'Description',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          shimmerChild(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                _ShimmerLine(
                                  width: double.infinity,
                                  height: 12,
                                  radius: 3,
                                ),
                                SizedBox(height: 8),
                                _ShimmerLine(
                                  width: double.infinity,
                                  height: 12,
                                  radius: 3,
                                ),
                                SizedBox(height: 8),
                                _ShimmerLine(width: 240, height: 12, radius: 3),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),
                          Divider(height: 1, color: borderColor),
                          const SizedBox(height: 16),

                          Text(
                            'Specifications',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: surfaceColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: borderColor),
                            ),
                            child: shimmerChild(
                              Column(
                                children: List.generate(4, (i) {
                                  return Column(
                                    children: [
                                      if (i > 0) Divider(height: 1, color: borderColor),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            _ShimmerLine(
                                              width: 64 + (i * 8).toDouble(),
                                              height: 12,
                                              radius: 3,
                                            ),
                                            _ShimmerLine(
                                              width: 72 + (i * 6).toDouble(),
                                              height: 12,
                                              radius: 3,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),
                          Divider(height: 1, color: borderColor),
                          const SizedBox(height: 16),

                          Text(
                            'Reviews',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          shimmerChild(
                            Row(
                              children: const [
                                _ShimmerLine(width: 48, height: 40, radius: 6),
                                SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    children: [
                                      _ShimmerLine(
                                        width: double.infinity,
                                        height: 6,
                                        radius: 3,
                                      ),
                                      SizedBox(height: 6),
                                      _ShimmerLine(
                                        width: double.infinity,
                                        height: 6,
                                        radius: 3,
                                      ),
                                      SizedBox(height: 6),
                                      _ShimmerLine(
                                        width: double.infinity,
                                        height: 6,
                                        radius: 3,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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

        // Bottom bar — static shell, shimmer on price only
        Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
          decoration: BoxDecoration(
            color: surfaceColor,
            border: Border(top: BorderSide(color: borderColor)),
          ),
          child: SafeArea(
            top: false,
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBackground : const Color(0xFFF8F8FB),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: shimmerChild(
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          _ShimmerLine(width: 72, height: 16, radius: 4),
                          SizedBox(height: 4),
                          _ShimmerLine(width: 48, height: 10, radius: 3),
                        ],
                      ),
                    ),
                  ),
                  Container(width: 1, height: 30, color: borderColor),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Add to Cart',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: mutedText.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TrustGridPlaceholder extends StatelessWidget {
  final Color surfaceColor;
  final Color borderColor;
  final Widget Function(Widget child) shimmer;

  const _TrustGridPlaceholder({
    required this.surfaceColor,
    required this.borderColor,
    required this.shimmer,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _trustTile()),
            const SizedBox(width: 10),
            Expanded(child: _trustTile()),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _trustTile()),
            const SizedBox(width: 10),
            Expanded(child: _trustTile()),
          ],
        ),
      ],
    );
  }

  Widget _trustTile() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: shimmer(
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ShimmerLine(width: 48, height: 8, radius: 3),
                  SizedBox(height: 6),
                  _ShimmerLine(width: 64, height: 10, radius: 3),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShimmerLine extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const _ShimmerLine({
    this.width,
    required this.height,
    this.radius = 4,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
