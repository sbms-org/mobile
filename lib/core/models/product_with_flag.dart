import 'product_model.dart';

class ProductWithFlag {
  final Product product;
  final bool isFeatured;

  ProductWithFlag({required this.product, this.isFeatured = false});
}
