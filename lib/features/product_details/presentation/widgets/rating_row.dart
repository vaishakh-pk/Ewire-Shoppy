import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class RatingRow extends StatelessWidget {
  final double rating;
  final int? reviewCount;

  const RatingRow({super.key, required this.rating, this.reviewCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ...List.generate(5, (i) {
          if (i < rating.floor()) {
            return const Icon(
              Icons.star_rounded,
              size: 18,
              color: AppColors.star,
            );
          } else if (i < rating && rating - i >= 0.5) {
            return const Icon(
              Icons.star_half_rounded,
              size: 18,
              color: AppColors.star,
            );
          }
          return const Icon(
            Icons.star_border_rounded,
            size: 18,
            color: AppColors.star,
          );
        }),
        const SizedBox(width: 6),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        if (reviewCount != null) ...[
          const SizedBox(width: 4),
          Text(
            '($reviewCount reviews)',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ],
    );
  }
}
