import 'dart:convert';

import 'package:http/http.dart'
as http;

import 'package:petcare/screens/models/product_model.dart';
import 'package:petcare/screens/models/cart_model.dart';
import 'package:petcare/screens/data/current_user.dart';
import 'package:petcare/screens/models/order_model.dart';
import 'package:petcare/config/api_config.dart';

class MarketplaceService {

  static const String baseUrl =
      '${ApiConfig.serverBaseUrl}/api/marketplace';

  // =========================
  // GET ALL PRODUCTS
  // =========================
  static Future<List<ProductModel>>
  getProducts() async {

    try {

      final response =
      await http.get(

        Uri.parse(
          '$baseUrl/products',
        ),

        headers: {

          'Authorization':
          'Bearer $authToken',
        },
      );
      print(response.statusCode);

      print(response.body);

      if (response.statusCode == 200) {

        final List data =
        jsonDecode(response.body);

        return data.map((json) {

          return ProductModel.fromJson(json);

        }).toList();

      } else {

        return [];
      }

    } catch (e) {

      print(e);

      return [];
    }
  }

  // =========================
// ADD TO CART
// =========================
  static Future<bool>
  addToCart(

      int productId,
      int quantity,
      String token,

      ) async {

    try {

      final response =
      await http.post(

        Uri.parse(
          '$baseUrl/cart/add',
        ),

        headers: {

          'Content-Type':
          'application/json',

          'Authorization':
          'Bearer $token',
        },

        body: jsonEncode({

          'product_id':
          productId,

          'quantity':
          quantity,
        }),
      );

      print(response.statusCode);
      print(response.body);

      return response.statusCode == 201;

    } catch (e) {

      print(e);

      return false;
    }
  }

  // =========================
// GET CART ITEMS
// =========================
  static Future<List<CartModel>>
  getCartItems(
      String token,
      ) async {

    try {

      final response =
      await http.get(

        Uri.parse(
          '$baseUrl/cart',
        ),

        headers: {

          'Authorization':
          'Bearer $authToken',
        },
      );

      if (response.statusCode == 200) {

        final List data =
        jsonDecode(response.body);

        return data.map((json) {

          return CartModel.fromJson(json);

        }).toList();

      } else {

        return [];
      }

    } catch (e) {

      print(e);

      return [];
    }
  }

  static Future<bool> removeCartItem(
      int cartId,
      String token,
      ) async {

    try {

      final response =
      await http.delete(

        Uri.parse(
          '$baseUrl/cart/$cartId',
        ),

        headers: {

          'Authorization':
          'Bearer $token',
        },
      );

      return response.statusCode == 200;

    } catch (e) {

      print(e);

      return false;
    }
  }

  static Future<bool> placeOrder(

      List<CartModel> cartItems,

      String address,

      String phone,

      String paymentMethod,

      String token,

      ) async {

    try {

      final response =
      await http.post(

        Uri.parse('$baseUrl/orders'),

        headers: {

          'Content-Type':
          'application/json',

          'Authorization':
          'Bearer $token',
        },

        body: jsonEncode({

          'cartItems':

          cartItems.map((item) {

            return {

              'product_id':
              item.product.id,

              'quantity':
              item.quantity,
            };

          }).toList(),

          'address': address,

          'phone': phone,

          'payment_method':
          paymentMethod,
        }),
      );

      print(response.statusCode);
      print(response.body);

      return response.statusCode == 201;

    } catch (e) {

      print(e);

      return false;
    }
  }

  static Future<List<OrderModel>>
  getMyOrders() async {

    try {

      final response =
      await http.get(

        Uri.parse(
          '$baseUrl/orders',
        ),

        headers: {

          'Authorization':
          'Bearer $authToken',
        },
      );
      print(response.statusCode);

      print(response.body);

      if (response.statusCode == 200) {

        final data =
        jsonDecode(response.body);

        print(data);

        final List<OrderModel> orders =
        (data as List)
            .map(
              (item) =>
              OrderModel.fromJson(item),
        )
            .toList();

        print(orders);
        if (orders.isNotEmpty && orders[0].items.isNotEmpty) {
          print(orders[0].items);
          print(orders[0].items[0].product.name);
        }
        return orders;
      }

      return [];

    } catch (e) {

      print(e);

      return [];
    }
  }

  static Future<List<OrderModel>>
  getAllOrders() async {

    try {

      final response =
      await http.get(

        Uri.parse(
          '$baseUrl/admin/orders',
        ),

        headers: {

          'Authorization':
          'Bearer $authToken',
        },
      );

      if (response.statusCode == 200) {
        print('getAllOrders status: ${response.statusCode}');
        print('getAllOrders body: ${response.body}');
        final List data =
        jsonDecode(response.body);

        return data.map((json) {

          return OrderModel.fromJson(json);

        }).toList();
      }

      return [];

    } catch (e) {

      print(e);

      return [];
    }
  }

  static Future<bool>
  updateOrderStatus(

      int orderId,
      String status,

      ) async {

    try {

      final response =
      await http.put(

        Uri.parse(
          '$baseUrl/admin/orders/$orderId',
        ),

        headers: {

          'Content-Type':
          'application/json',

          'Authorization':
          'Bearer $authToken',
        },

        body: jsonEncode({

          'order_status': status,
        }),
      );

      return response.statusCode == 200;

    } catch (e) {

      print(e);

      return false;
    }
  }
}
