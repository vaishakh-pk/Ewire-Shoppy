import 'package:flutter_test/flutter_test.dart';
import 'package:ewire_shoppy/core/constants/app_constants.dart';
import 'package:ewire_shoppy/core/constants/api_constants.dart';
import 'package:ewire_shoppy/core/utils/discount_helper.dart';

void main() {
  group('AppConstants', () {
    test('exposes app branding values', () {
      expect(AppConstants.appName, 'Ewire Shoppy');
      expect(AppConstants.appTagline, 'Discover. Shop. Enjoy.');
      expect(AppConstants.shippingCost, greaterThan(0));
    });
  });

  group('ApiConstants', () {
    test('points at DummyJSON base URL', () {
      expect(ApiConstants.baseUrl, 'https://dummyjson.com');
    });
  });

  group('DiscountHelper', () {
    test('calculates original price from discounted price and percentage', () {
      expect(
        DiscountHelper.originalPrice(80, 20),
        closeTo(100, 0.01),
      );
    });

    test('returns discounted price unchanged when discount is zero', () {
      expect(DiscountHelper.originalPrice(50, 0), 50);
    });
  });
}
