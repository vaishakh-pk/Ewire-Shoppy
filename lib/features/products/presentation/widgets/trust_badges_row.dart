import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';

class TrustBadgesRow extends StatelessWidget {
  const TrustBadgesRow({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final badges = [
      const _BadgeItem(
        icon: LucideIcons.truck,
        title: 'Free Shipping',
        subtitle: 'Orders over ₹4,000',
      ),
      const _BadgeItem(
        icon: LucideIcons.rotateCcw,
        title: 'Easy Returns',
        subtitle: 'Within 7 days',
      ),
      const _BadgeItem(
        icon: LucideIcons.shieldCheck,
        title: 'Secure Payment',
        subtitle: '100% protected',
      ),
      const _BadgeItem(
        icon: LucideIcons.headphones,
        title: '24/7 Support',
        subtitle: "We're here",
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: badges.map((badge) {
          return Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isDark 
                        ? AppColors.primary.withValues(alpha: 0.15) 
                        : const Color(0xFFF1F0FF),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      badge.icon,
                      color: isDark ? AppColors.primaryLight : AppColors.primary,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      badge.title,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      badge.subtitle,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w500,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _BadgeItem {
  final IconData icon;
  final String title;
  final String subtitle;

  const _BadgeItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}
