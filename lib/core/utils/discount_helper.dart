class DiscountHelper {
  DiscountHelper._();

  /// DummyJSON price is the discounted price.
  /// originalPrice = price / (1 - discountPercentage / 100)
  static double originalPrice(double price, double discountPercentage) {
    if (discountPercentage <= 0) return price;
    return price / (1 - discountPercentage / 100);
  }

  static double savings(double price, double discountPercentage) {
    return originalPrice(price, discountPercentage) - price;
  }

  static String formatDiscount(double discountPercentage) {
    return '-${discountPercentage.toStringAsFixed(0)}%';
  }
}
