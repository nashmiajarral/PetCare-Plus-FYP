import 'package:petcare/screens/models/product_model.dart';

import 'package:petcare/screens/services/admin_service.dart';

import 'current_user.dart';

List<ProductModel>
productData = [];

Future<void>
fetchProducts() async {

  final products =
  await AdminService
      .getAllProducts(
    authToken!,
  );

  productData = products;
}
