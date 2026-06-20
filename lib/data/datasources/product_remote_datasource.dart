import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_exception.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/product_response_model.dart';

class ProductRemoteDatasource {
  final Dio _dio;

  const ProductRemoteDatasource(this._dio);

  Future<ProductResponseModel> getProducts({
    int limit = 20,
    int skip = 0,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.products,
        queryParameters: {'limit': limit, 'skip': skip},
      );
      return ProductResponseModel.fromJson(response.data as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }

  Future<ProductModel> getProductById(int id) async {
    try {
      final response = await _dio.get(ApiConstants.productById(id));
      return ProductModel.fromJson(response.data as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }

  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _dio.get(ApiConstants.categories);
      final list = response.data as List<dynamic>;
      return list
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }

  Future<ProductResponseModel> getProductsByCategory(
    String category, {
    int limit = 20,
    int skip = 0,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.productsByCategory(category),
        queryParameters: {'limit': limit, 'skip': skip},
      );
      return ProductResponseModel.fromJson(response.data as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }

  Future<ProductResponseModel> searchProducts(String query) async {
    try {
      final response = await _dio.get(
        ApiConstants.search,
        queryParameters: {'q': query},
      );
      return ProductResponseModel.fromJson(response.data as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }
}
