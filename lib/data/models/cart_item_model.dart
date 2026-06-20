import 'package:hive/hive.dart';

part 'cart_item_model.g.dart';

@HiveType(typeId: 0)
class CartItemModel extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String thumbnail;

  @HiveField(3)
  final String brand;

  @HiveField(4)
  final double price;

  @HiveField(5)
  final double discountPercentage;

  @HiveField(6)
  int quantity;

  CartItemModel({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.brand,
    required this.price,
    required this.discountPercentage,
    required this.quantity,
  });

  double get total => price * quantity;

  CartItemModel copyWith({int? quantity}) {
    return CartItemModel(
      id: id,
      title: title,
      thumbnail: thumbnail,
      brand: brand,
      price: price,
      discountPercentage: discountPercentage,
      quantity: quantity ?? this.quantity,
    );
  }
}
