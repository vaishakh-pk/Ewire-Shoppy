import '../../../data/models/cart_item_model.dart';

class CartState {
  final List<CartItemModel> items;
  final bool isLoading;

  const CartState({
    this.items = const [],
    this.isLoading = false,
  });

  CartState copyWith({List<CartItemModel>? items, bool? isLoading}) {
    return CartState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  int get cartCount => items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      items.fold(0, (sum, item) => sum + item.price * item.quantity);

  double get shipping => items.isEmpty ? 0.0 : 9.99;

  double get discount => items.fold(
        0.0,
        (sum, item) {
          final orig = item.price / (1 - item.discountPercentage / 100);
          return sum + (orig - item.price) * item.quantity;
        },
      );

  double get total => subtotal + shipping;

  bool isInCart(int productId) =>
      items.any((item) => item.id == productId);

  int getQuantity(int productId) {
    try {
      return items.firstWhere((item) => item.id == productId).quantity;
    } catch (_) {
      return 0;
    }
  }
}
