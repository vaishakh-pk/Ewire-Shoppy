import '../models/cart_item_model.dart';

abstract class CartRepository {
  List<CartItemModel> getCartItems();
  Future<void> saveCartItems(List<CartItemModel> items);
  Future<void> clearCart();
}
