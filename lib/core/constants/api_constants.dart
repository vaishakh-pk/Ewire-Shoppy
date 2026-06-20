class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://dummyjson.com';

  static const String products = '/products';
  static const String categories = '/products/categories';
  static const String search = '/products/search';

  static String productById(int id) => '/products/$id';
  static String productsByCategory(String category) =>
      '/products/category/$category';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
