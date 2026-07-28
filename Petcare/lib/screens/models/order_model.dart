import 'cart_model.dart';
import 'product_model.dart';

class OrderModel {
  int? id;

  int? userId;

  List<CartModel> items;

  String address;

  String phone;

  String paymentMethod;

  double total;

  String status;

  String trackingNumber;

  String estimatedDelivery;

  String orderDate;

  OrderModel({
    this.id,
    this.userId,
    required this.items,
    required this.address,
    required this.phone,
    required this.paymentMethod,
    required this.total,
    required this.status,
    required this.trackingNumber,
    required this.estimatedDelivery,
    required this.orderDate,
  });

  // FROM JSON
  factory OrderModel.fromJson(
      Map<String, dynamic> json) {
    return OrderModel(
      id: json['order_id'],

      userId: json['user_id'],

      items: json['OrderItems'] != null
          ? (json['OrderItems'] as List)
          .map(
            (item) => CartModel(

          quantity: item['quantity'],

          product: ProductModel.fromJson(
            item['Product'],
          ),
        ),
      )
          .toList()
          : [],

      address: json['address'] ?? '',

      phone: json['phone'] ?? '',

      paymentMethod:
      json['payment_method'] ?? '',

      total: double.parse(
        json['total_amount']
            .toString(),
      ),

      status:
      json['order_status'] ?? '',

      trackingNumber:
      json['tracking_number'] ?? '',

      estimatedDelivery:
      json['estimated_delivery'] ?? '',

      orderDate:
      json['created_at'] ?? '',
    );
  }

  // TO JSON
  Map<String, dynamic> toJson() {
    return {
      'order_id': id,

      'user_id': userId,

      'address': address,

      'phone': phone,

      'payment_method':
      paymentMethod,

      'total_amount': total,

      'order_status': status,

      'tracking_number':
      trackingNumber,

      'estimated_delivery':
      estimatedDelivery,

      'created_at': orderDate,
    };
  }
}
