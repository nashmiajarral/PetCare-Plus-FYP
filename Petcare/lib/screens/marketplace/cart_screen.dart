import 'package:flutter/material.dart';

import 'package:petcare/utils/app_colors.dart';

import 'package:petcare/screens/data/cart_data.dart';
import 'package:petcare/screens/marketplace/checkout_screen.dart';
import 'package:petcare/screens/services/marketplace_service.dart';
import 'package:petcare/screens/data/current_user.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() =>
      _CartScreenState();
}

class _CartScreenState
    extends State<CartScreen> {
  @override
  void initState() {

    super.initState();

    loadCart();
  }
  Future<void> loadCart() async {

    final items =
    await MarketplaceService
        .getCartItems(
      authToken!,
    );

    setState(() {

      cartItems = items;
    });
  }

  // =========================
  // TOTAL PRICE
  // =========================
  double get totalPrice {

    double total = 0;

    for (var item in cartItems) {

      total +=
          item.product.price * item.quantity;
    }

    return total;
  }

  // =========================
  // INCREASE QUANTITY
  // =========================
  void increaseQuantity(int index) {

    setState(() {

      cartItems[index].quantity++;
    });
  }

  // =========================
  // DECREASE QUANTITY
  // =========================
  void decreaseQuantity(int index) {

    if (cartItems[index].quantity > 1) {

      setState(() {

        cartItems[index].quantity--;
      });
    }
  }

  // =========================
  // REMOVE ITEM
  // =========================
  Future<void> removeItem(
      int index,
      ) async {

    final item = cartItems[index];

    final success =
    await MarketplaceService
        .removeCartItem(

      item.cartId!,

      authToken!,
    );

    if (success) {

      final productName =
          item.product.name;

      setState(() {

        cartItems.removeAt(index);
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content: Text(
            "$productName removed from cart",
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
      const Color(0xffF5F6FA),

      // =========================
      // APPBAR
      // =========================
      appBar: AppBar(

        backgroundColor:
        AppColors.scaffoldBackground,

        surfaceTintColor: Colors.white,
        elevation: 1,

        automaticallyImplyLeading: false,

        titleSpacing: 0,

        title: Row(
          children: [

            // BACK
            IconButton(
              onPressed: () {
                Navigator.pop(context);
              },

              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.black,
              ),
            ),

            const SizedBox(width: 4),

            // LOGO
            const Icon(
              Icons.pets,
              color: AppColors.primary,
            ),

            const SizedBox(width: 6),

            // TITLE
            const Text(
              "Shopping Cart",

              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
          ],
        ),
      ),

      // =========================
      // EMPTY CART
      // =========================
      body: cartItems.isEmpty

          ? const Center(
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,

          children: [

            Icon(
              Icons.shopping_cart_outlined,
              size: 90,
              color: Colors.grey,
            ),

            SizedBox(height: 20),

            Text(
              "Your cart is empty",

              style: TextStyle(
                fontSize: 24,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            SizedBox(height: 10),

            Text(
              "Add products to continue shopping",

              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      )

      // =========================
      // CART ITEMS
      // =========================
          : Padding(
        padding:
        const EdgeInsets.all(20),

        child: Column(
          children: [

            // =========================
            // CART LIST
            // =========================
            Expanded(
              child: ListView.builder(

                itemCount:
                cartItems.length,

                itemBuilder:
                    (context, index) {

                  final item =
                  cartItems[index];

                  return Container(

                    margin:
                    const EdgeInsets.only(
                      bottom: 20,
                    ),

                    padding:
                    const EdgeInsets.all(
                      16,
                    ),

                    decoration:
                    BoxDecoration(
                      color: Colors.white,

                      borderRadius:
                      BorderRadius.circular(
                        25,
                      ),
                    ),

                    child: Row(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,

                      children: [

                        // IMAGE
                        ClipRRect(

                          borderRadius:
                          BorderRadius.circular(
                            20,
                          ),

                          child:
                          Image.network(

                            item.product.image,

                            width: 120,
                            height: 120,

                            fit: BoxFit.fill,

                            errorBuilder:
                                (context, error, stackTrace) {

                              return Container(

                                width: 120,
                                height: 120,

                                color: Colors.grey.shade200,

                                child: const Icon(
                                  Icons.image_not_supported,
                                  color: Colors.grey,
                                  size: 40,
                                ),
                              );
                            },
                          ),
                        ),

                        const SizedBox(
                            width: 20),

                        // INFO
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,

                            children: [

                              // NAME
                              Text(
                                item.product.name,

                                style:
                                const TextStyle(
                                  fontSize:
                                  22,

                                  fontWeight:
                                  FontWeight.bold,
                                ),
                              ),

                              const SizedBox(
                                  height: 10),

                              // PRICE
                              Text(
                                "Rs. ${item.product.price}",

                                style:
                                const TextStyle(
                                  fontSize:
                                  18,
                                  color:
                                  Colors.grey,
                                ),
                              ),

                              const SizedBox(
                                  height: 20),

                              // QUANTITY
                              Row(
                                children: [

                                  // MINUS
                                  GestureDetector(
                                    onTap: () {
                                      decreaseQuantity(
                                          index);
                                    },

                                    child:
                                    Container(
                                      padding:
                                      const EdgeInsets.all(
                                        12,
                                      ),

                                      decoration:
                                      BoxDecoration(
                                        color: Colors
                                            .grey
                                            .shade200,

                                        borderRadius:
                                        BorderRadius.circular(
                                          14,
                                        ),
                                      ),

                                      child:
                                      const Icon(
                                        Icons
                                            .remove,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(
                                      width:
                                      25),

                                  Text(
                                    item.quantity
                                        .toString(),

                                    style:
                                    const TextStyle(
                                      fontSize:
                                      24,

                                      fontWeight:
                                      FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(
                                      width:
                                      25),

                                  // PLUS
                                  GestureDetector(
                                    onTap: () {
                                      increaseQuantity(
                                          index);
                                    },

                                    child:
                                    Container(
                                      padding:
                                      const EdgeInsets.all(
                                        12,
                                      ),

                                      decoration:
                                      BoxDecoration(
                                        color: Colors
                                            .grey
                                            .shade200,

                                        borderRadius:
                                        BorderRadius.circular(
                                          14,
                                        ),
                                      ),

                                      child:
                                      const Icon(
                                        Icons
                                            .add,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // RIGHT
                        Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.end,

                          children: [

                            // DELETE
                            IconButton(
                              onPressed: () {
                                removeItem(
                                    index);
                              },

                              icon:
                              const Icon(
                                Icons.delete,

                                color:
                                Colors.red,
                              ),
                            ),

                            const SizedBox(
                                height: 40),

                            // TOTAL
                            Text(
                              "Rs. ${(item.product.price * item.quantity).toStringAsFixed(2)}",

                              style:
                              const TextStyle(
                                fontSize: 22,

                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // =========================
            // SUMMARY
            // =========================
            Container(

              padding:
              const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius:
                BorderRadius.circular(25),
              ),

              child: Column(
                children: [

                  // SUBTOTAL
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,

                    children: [

                      const Text(
                        "Subtotal",

                        style: TextStyle(
                          fontSize: 20,
                        ),
                      ),

                      Text(
                        "Rs. ${totalPrice.toStringAsFixed(2)}",

                        style:
                        const TextStyle(
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                      height: 20),

                  // TOTAL
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,

                    children: [

                      const Text(
                        "Total",

                        style: TextStyle(
                          fontSize: 24,

                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      Text(
                        "Rs. ${totalPrice.toStringAsFixed(2)}",

                        style:
                        const TextStyle(
                          fontSize: 24,

                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                      height: 30),

                  // CHECKOUT
                  SizedBox(
                    width: double.infinity,

                    child:
                    ElevatedButton(

                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CheckoutScreen(
                              isBuyNow: false,
                            ),

                          ),
                        );
                      },

                      style:
                      ElevatedButton.styleFrom(

                        backgroundColor:
                        AppColors.primary,

                        padding:
                        const EdgeInsets.symmetric(
                          vertical: 18,
                        ),

                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(
                            18,
                          ),
                        ),
                      ),

                      child: const Text(
                        "Proceed to Checkout",

                        style: TextStyle(
                          color:
                          Colors.white,

                          fontSize: 22,

                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
