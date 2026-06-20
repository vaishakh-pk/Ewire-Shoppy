import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/datasources/cart_local_datasource.dart';
import '../../../data/models/cart_item_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repositories/cart_repository.dart';
import '../../../data/repositories/cart_repository_impl.dart';
import 'cart_state.dart';

final cartLocalDatasourceProvider = Provider<CartLocalDatasource>(
  (ref) => CartLocalDatasource(),
);

final cartRepositoryProvider = Provider<CartRepository>(
  (ref) =>
      CartRepositoryImpl(ref.watch(cartLocalDatasourceProvider)),
);

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  final repo = ref.watch(cartRepositoryProvider);
  return CartNotifier(repo);
});

class CartNotifier extends StateNotifier<CartState> {
  final CartRepository _repo;

  CartNotifier(this._repo) : super(const CartState()) {
    _loadFromStorage();
  }

  void _loadFromStorage() {
    final items = _repo.getCartItems();
    state = state.copyWith(items: items);
  }

  Future<void> _persist() async {
    await _repo.saveCartItems(state.items);
  }

  void addToCart(ProductModel product, {int quantity = 1}) {
    final existing = state.items.indexWhere((i) => i.id == product.id);
    if (existing >= 0) {
      // Increment
      final updated = List<CartItemModel>.from(state.items);
      updated[existing] = updated[existing].copyWith(
        quantity: updated[existing].quantity + quantity,
      );
      state = state.copyWith(items: updated);
    } else {
      // Add new
      final item = CartItemModel(
        id: product.id,
        title: product.title,
        thumbnail: product.thumbnail,
        brand: product.brand ?? product.category,
        price: product.price,
        discountPercentage: product.discountPercentage,
        quantity: quantity,
      );
      state = state.copyWith(items: [...state.items, item]);
    }
    _persist();
  }

  void removeFromCart(int productId) {
    state = state.copyWith(
      items: state.items.where((i) => i.id != productId).toList(),
    );
    _persist();
  }

  void increaseQuantity(int productId) {
    final updated = state.items.map((item) {
      if (item.id == productId) {
        return item.copyWith(quantity: item.quantity + 1);
      }
      return item;
    }).toList();
    state = state.copyWith(items: updated);
    _persist();
  }

  void decreaseQuantity(int productId) {
    final item = state.items.firstWhere((i) => i.id == productId,
        orElse: () => CartItemModel(
              id: productId,
              title: '',
              thumbnail: '',
              brand: '',
              price: 0,
              discountPercentage: 0,
              quantity: 0,
            ));
    if (item.quantity <= 1) {
      removeFromCart(productId);
    } else {
      final updated = state.items.map((i) {
        if (i.id == productId) return i.copyWith(quantity: i.quantity - 1);
        return i;
      }).toList();
      state = state.copyWith(items: updated);
      _persist();
    }
  }

  Future<void> clearCart() async {
    state = const CartState();
    await _repo.clearCart();
  }

  // Convenience getters (delegates to CartState)
  int getProductQuantity(int productId) => state.getQuantity(productId);
  bool isProductInCart(int productId) => state.isInCart(productId);
}
