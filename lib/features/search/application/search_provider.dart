import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/product_response_model.dart';
import '../../products/application/product_provider.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchProductsProvider =
    FutureProvider<ProductResponseModel>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.trim().isEmpty) {
    return const ProductResponseModel(
      products: [],
      total: 0,
      skip: 0,
      limit: 0,
    );
  }
  final repo = ref.watch(productRepositoryProvider);
  return repo.searchProducts(query.trim());
});
