import '../datasources/wishlist_local_datasource.dart';
import '../models/product_model.dart';
import 'wishlist_repository.dart';

class WishlistRepositoryImpl implements WishlistRepository {
  final WishlistLocalDatasource _localDatasource;

  WishlistRepositoryImpl(this._localDatasource);

  @override
  List<ProductModel> getWishlistItems() {
    return _localDatasource.getAll();
  }

  @override
  Future<void> saveWishlistItems(List<ProductModel> items) async {
    await _localDatasource.saveAll(items);
  }

  @override
  Future<void> clearWishlist() async {
    await _localDatasource.clear();
  }
}
