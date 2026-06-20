import 'dart:convert';
import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../models/cart_item_model.dart';

class CartLocalDatasource {
  Box get _box => Hive.box(AppConstants.cartBox);

  List<CartItemModel> getAll() {
    final raw = _box.get('items');
    if (raw == null) return [];
    final list = jsonDecode(raw as String) as List<dynamic>;
    return list
        .map((e) => _fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAll(List<CartItemModel> items) async {
    final encoded = jsonEncode(items.map(_toMap).toList());
    await _box.put('items', encoded);
  }

  Future<void> clear() async {
    await _box.put('items', null);
  }

  Map<String, dynamic> _toMap(CartItemModel item) => {
        'id': item.id,
        'title': item.title,
        'thumbnail': item.thumbnail,
        'brand': item.brand,
        'price': item.price,
        'discountPercentage': item.discountPercentage,
        'quantity': item.quantity,
      };

  CartItemModel _fromMap(Map<String, dynamic> map) => CartItemModel(
        id: map['id'] as int,
        title: map['title'] as String,
        thumbnail: map['thumbnail'] as String,
        brand: map['brand'] as String,
        price: (map['price'] as num).toDouble(),
        discountPercentage: (map['discountPercentage'] as num).toDouble(),
        quantity: map['quantity'] as int,
      );
}
