import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/product_response_model.dart';

abstract class ProductRepository {
  Future<ProductResponseModel> getProducts({int limit, int skip});
  Future<ProductModel> getProductById(int id);
  Future<List<CategoryModel>> getCategories();
  Future<ProductResponseModel> getProductsByCategory(String category, {int limit, int skip});
  Future<ProductResponseModel> searchProducts(String query);
}
