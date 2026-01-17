import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

final productListProvider = FutureProvider<List<Product>>((ref) async {
  final response = await ApiService.getProducts();
  if (response.success && response.data != null) {
    return response.data!;
  } else {
    throw Exception(response.message ?? 'Failed to load products');
  }
});
