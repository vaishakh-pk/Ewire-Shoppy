import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Currently selected category slug. null = "All"
final selectedCategoryProvider = StateProvider<String?>((ref) => null);
