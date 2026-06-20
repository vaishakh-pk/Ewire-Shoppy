import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/product_model.dart';
import '../../products/application/product_provider.dart';

final productDetailsProvider = FutureProvider.family<ProductModel, int>(
  (ref, id) async {
    final repo = ref.watch(productRepositoryProvider);
    return repo.getProductById(id);
  },
);
