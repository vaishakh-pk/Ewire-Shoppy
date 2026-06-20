import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';

class ProductSearchBar extends StatelessWidget {
  const ProductSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkSurface : const Color(0xFFF5F5F7);
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFEFEFEF);
    final iconColor = isDark ? Colors.white : Colors.black87;
    final hintColor = isDark ? AppColors.darkTextHint : AppColors.lightTextSecondary;

    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => context.push('/search'),
            child: AbsorbPointer(
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    Icon(
                      LucideIcons.search,
                      size: 20,
                      color: hintColor,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Search for products, brands...',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: hintColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () {
            context.push('/search');
          },
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Center(
              child: Icon(
                LucideIcons.slidersHorizontal,
                size: 20,
                color: iconColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
