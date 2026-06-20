import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/datasources/wishlist_local_datasource.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repositories/wishlist_repository.dart';
import '../../../data/repositories/wishlist_repository_impl.dart';
import 'wishlist_state.dart';

final wishlistLocalDatasourceProvider = Provider<WishlistLocalDatasource>(
  (ref) => WishlistLocalDatasource(),
);

final wishlistRepositoryProvider = Provider<WishlistRepository>(
  (ref) =>
      WishlistRepositoryImpl(ref.watch(wishlistLocalDatasourceProvider)),
);

final wishlistProvider = StateNotifierProvider<WishlistNotifier, WishlistState>((ref) {
  final repo = ref.watch(wishlistRepositoryProvider);
  return WishlistNotifier(repo);
});

class WishlistNotifier extends StateNotifier<WishlistState> {
  final WishlistRepository _repo;

  WishlistNotifier(this._repo) : super(const WishlistState()) {
    _loadFromStorage();
  }

  void _loadFromStorage() {
    final items = _repo.getWishlistItems();
    state = state.copyWith(items: items);
  }

  Future<void> _persist() async {
    await _repo.saveWishlistItems(state.items);
  }

  void toggleFavorite(ProductModel product) {
    final isFav = state.isFavorite(product.id);
    if (isFav) {
      state = state.copyWith(
        items: state.items.where((i) => i.id != product.id).toList(),
      );
    } else {
      state = state.copyWith(items: [...state.items, product]);
    }
    _persist();
  }

  Future<void> clearWishlist() async {
    state = const WishlistState();
    await _repo.clearWishlist();
  }
}
