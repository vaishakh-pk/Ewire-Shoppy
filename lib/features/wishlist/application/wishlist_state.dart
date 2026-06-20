import '../../../data/models/product_model.dart';

class WishlistState {
  final List<ProductModel> items;

  const WishlistState({this.items = const []});

  bool isFavorite(int id) => items.any((item) => item.id == id);

  WishlistState copyWith({List<ProductModel>? items}) {
    return WishlistState(items: items ?? this.items);
  }
}
