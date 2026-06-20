import '../datasources/product_remote_datasource.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/product_response_model.dart';
import 'product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDatasource _datasource;

  const ProductRepositoryImpl(this._datasource);

  @override
  Future<ProductResponseModel> getProducts({int limit = 20, int skip = 0}) =>
      _datasource.getProducts(limit: limit, skip: skip);

  @override
  Future<ProductModel> getProductById(int id) =>
      _datasource.getProductById(id);

  @override
  Future<List<CategoryModel>> getCategories() =>
      _datasource.getCategories();

  @override
  Future<ProductResponseModel> getProductsByCategory(
    String category, {
    int limit = 20,
    int skip = 0,
  }) =>
      _datasource.getProductsByCategory(category, limit: limit, skip: skip);

  @override
  Future<ProductResponseModel> searchProducts(String query) =>
      _datasource.searchProducts(query);
}
