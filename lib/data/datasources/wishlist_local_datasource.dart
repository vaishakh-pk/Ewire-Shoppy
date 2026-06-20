import 'dart:convert';
import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../models/product_model.dart';

class WishlistLocalDatasource {
  Box get _box => Hive.box(AppConstants.wishlistBox);

  List<ProductModel> getAll() {
    final raw = _box.get('items');
    if (raw == null) return [];
    final list = jsonDecode(raw as String) as List<dynamic>;
    return list
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAll(List<ProductModel> items) async {
    final encoded = jsonEncode(items.map((i) => i.toJson()).toList());
    await _box.put('items', encoded);
  }

  Future<void> clear() async {
    await _box.put('items', null);
  }
}
