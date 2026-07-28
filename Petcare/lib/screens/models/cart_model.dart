import 'product_model.dart';

class CartModel {

  int? cartId;

  int? userId;

  int? productId;

  ProductModel product;

  int quantity;

  String? createdAt;

  CartModel({

    this.cartId,

    this.userId,

    this.productId,

    required this.product,

    required this.quantity,

    this.createdAt,
  });

  // FROM JSON
  factory CartModel.fromJson(
      Map<String, dynamic> json) {

    return CartModel(

      cartId:
      json['cart_id'],

      userId:
      json['user_id'],

      productId:
      json['product_id'],

      product:
      ProductModel.fromJson(
        json['Product'],
      ),

      quantity:
      json['quantity'] ?? 1,

      createdAt:
      json['created_at'],
    );
  }

  // TO JSON
  Map<String, dynamic> toJson() {

    return {

      'cart_id': cartId,

      'user_id': userId,

      'product_id': productId,

      'product': product.toJson(),

      'quantity': quantity,

      'created_at': createdAt,
    };
  }
}
