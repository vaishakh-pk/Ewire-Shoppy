import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/app_colors.dart';

class AppCachedImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final bool showShimmerPlaceholder;

  const AppCachedImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.showShimmerPlaceholder = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Widget image = CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => showShimmerPlaceholder
          ? Shimmer.fromColors(
              baseColor: isDark
                  ? AppColors.shimmerBaseDark
                  : AppColors.shimmerBase,
              highlightColor: isDark
                  ? AppColors.shimmerHighlightDark
                  : AppColors.shimmerHighlight,
              child: Container(
                width: width,
                height: height,
                color: isDark
                    ? AppColors.shimmerBaseDark
                    : AppColors.shimmerBase,
              ),
            )
          : const SizedBox.shrink(),
      errorWidget: (context, url, error) => Container(
        width: width,
        height: height,
        color: isDark ? AppColors.darkCard : AppColors.lightBorder,
        child: const Icon(Icons.image_not_supported_outlined,
            color: AppColors.lightTextHint),
      ),
    );

    if (borderRadius != null) {
      image = ClipRRect(borderRadius: borderRadius!, child: image);
    }
    return image;
  }
}
