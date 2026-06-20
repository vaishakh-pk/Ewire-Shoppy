import '../datasources/cart_local_datasource.dart';
import '../models/cart_item_model.dart';
import 'cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  final CartLocalDatasource _datasource;

  const CartRepositoryImpl(this._datasource);

  @override
  List<CartItemModel> getCartItems() => _datasource.getAll();

  @override
  Future<void> saveCartItems(List<CartItemModel> items) =>
      _datasource.saveAll(items);

  @override
  Future<void> clearCart() => _datasource.clear();
}
