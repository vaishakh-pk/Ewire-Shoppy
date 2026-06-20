import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../data/datasources/product_remote_datasource.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/product_response_model.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/repositories/product_repository_impl.dart';

final dioProvider = Provider<Dio>((ref) => DioClient.instance);

final productRemoteDatasourceProvider = Provider<ProductRemoteDatasource>(
  (ref) => ProductRemoteDatasource(ref.watch(dioProvider)),
);

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepositoryImpl(ref.watch(productRemoteDatasourceProvider)),
);

final productsProvider = FutureProvider.family<ProductResponseModel, String?>(
  (ref, category) async {
    final repo = ref.watch(productRepositoryProvider);
    if (category == null || category.isEmpty) {
      return repo.getProducts(limit: 100);
    }
    return repo.getProductsByCategory(category, limit: 100);
  },
);

// Flash Deals: top 6 products by discount
final flashDealsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final response = await ref.watch(productsProvider(null).future);
  final sorted = List<ProductModel>.from(response.products)
    ..sort((a, b) => b.discountPercentage.compareTo(a.discountPercentage));
  return sorted.take(6).toList();
});

// Best Selling: top 6 products by rating
final bestSellingProvider = FutureProvider<List<ProductModel>>((ref) async {
  final response = await ref.watch(productsProvider(null).future);
  final sorted = List<ProductModel>.from(response.products)
    ..sort((a, b) => b.rating.compareTo(a.rating));
  return sorted.take(6).toList();
});
