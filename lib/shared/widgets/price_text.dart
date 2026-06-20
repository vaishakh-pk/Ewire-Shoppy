import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';

class PriceText extends StatelessWidget {
  final double price;
  final double? originalPrice;
  final double fontSize;
  final double? originalFontSize;
  final FontWeight fontWeight;

  const PriceText({
    super.key,
    required this.price,
    this.originalPrice,
    this.fontSize = 16,
    this.originalFontSize,
    this.fontWeight = FontWeight.w700,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 2,
      children: [
        Text(
          CurrencyFormatter.format(price),
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: fontWeight,
            color: AppColors.primary,
          ),
        ),
        if (originalPrice != null && originalPrice! > price)
          Text(
            CurrencyFormatter.format(originalPrice!),
            style: TextStyle(
              fontSize: originalFontSize ?? fontSize * 0.82,
              fontWeight: FontWeight.w400,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.45),
              decoration: TextDecoration.lineThrough,
            ),
          ),
      ],
    );
  }
}
