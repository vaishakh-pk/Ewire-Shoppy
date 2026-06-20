import '../models/product_model.dart';

abstract class WishlistRepository {
  List<ProductModel> getWishlistItems();
  Future<void> saveWishlistItems(List<ProductModel> items);
  Future<void> clearWishlist();
}
