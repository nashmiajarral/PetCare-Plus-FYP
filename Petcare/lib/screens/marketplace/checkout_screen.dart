import 'package:flutter/material.dart';

import 'package:petcare/utils/app_colors.dart';

import 'package:petcare/screens/data/cart_data.dart';

import 'package:petcare/screens/data/order_data.dart';

import 'package:petcare/screens/models/order_model.dart';
import 'package:petcare/screens/marketplace/marketplace_screen.dart';
import 'package:petcare/screens/services/marketplace_service.dart';

import 'package:petcare/screens/data/current_user.dart';

class CheckoutScreen extends StatefulWidget {

  final bool isBuyNow;

  const CheckoutScreen({

    super.key,

    required this.isBuyNow,
  });

  @override
  State<CheckoutScreen> createState() =>
      _CheckoutScreenState();
}

class _CheckoutScreenState
    extends State<CheckoutScreen> {

  // =========================
  // CONTROLLERS
  // =========================
  final TextEditingController
  addressController =
  TextEditingController();

  final TextEditingController
  phoneController =
  TextEditingController();

  // =========================
  // PAYMENT METHOD
  // =========================
  String paymentMethod =
      "Cash on Delivery";

  // =========================
  // DELIVERY FEE
  // =========================
  double deliveryFee = 5;

  // =========================
  // SUBTOTAL
  // =========================
  double get subtotal {

    double total = 0;

    for (var item in cartItems) {

      total +=
          item.product.price * item.quantity;
    }

    return total;
  }

  // =========================
  // TOTAL
  // =========================
  double get total {

    return subtotal + deliveryFee;
  }

  // =========================
  // PLACE ORDER
  // =========================
  Future<void> placeOrder() async{
    // VALIDATION
    if (addressController.text.isEmpty ||
        phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(
          content: Text(
            "Please fill all fields",
          ),
        ),
      );

      return;
    }
    final success =
    await MarketplaceService.placeOrder(

      cartItems,

      addressController.text.trim(),

      phoneController.text.trim(),

      paymentMethod,

      authToken!,
    );

    if (success) {
      cartItems.clear();

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(

          content: Text(
            "Order placed successfully",
          ),

          backgroundColor:
          Colors.green,
        ),
      );

      Navigator.pop(context);
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(

          content: Text(
            "Failed to place order",
          ),

          backgroundColor:
          Colors.red,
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
              "Checkout",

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
      // BODY
      // =========================
      body: SingleChildScrollView(

        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            // =========================
            // DELIVERY INFO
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
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  const Text(
                    "Delivery Information",

                    style: TextStyle(
                      fontSize: 30,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // ADDRESS
                  const Text(
                    "Delivery Address *",

                    style: TextStyle(
                      fontSize: 20,
                      fontWeight:
                      FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller:
                    addressController,

                    maxLines: 4,

                    decoration: InputDecoration(
                      hintText:
                      "Enter your complete address",

                      filled: true,
                      fillColor:
                      Colors.grey.shade100,

                      border:
                      OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(
                          18,
                        ),

                        borderSide:
                        BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // PHONE
                  const Text(
                    "Phone Number *",

                    style: TextStyle(
                      fontSize: 20,
                      fontWeight:
                      FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller:
                    phoneController,

                    decoration: InputDecoration(
                      hintText:
                      "Enter your phone number",

                      filled: true,
                      fillColor:
                      Colors.grey.shade100,

                      border:
                      OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(
                          18,
                        ),

                        borderSide:
                        BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // PAYMENT
                  const Text(
                    "Payment Method",

                    style: TextStyle(
                      fontSize: 20,
                      fontWeight:
                      FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 12),

                  DropdownButtonFormField(

                    value: paymentMethod,

                    items: const [

                      DropdownMenuItem(
                        value:
                        "Cash on Delivery",

                        child: Text(
                          "Cash on Delivery",
                        ),
                      ),


                    ],

                    onChanged: (value) {

                      setState(() {

                        paymentMethod =
                            value.toString();
                      });
                    },

                    decoration: InputDecoration(
                      filled: true,

                      fillColor:
                      Colors.grey.shade100,

                      border:
                      OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(
                          18,
                        ),

                        borderSide:
                        BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 35),

                  // PLACE ORDER
                  SizedBox(
                    width: double.infinity,

                    child: ElevatedButton(

                      onPressed: placeOrder,

                      style:
                      ElevatedButton.styleFrom(

                        backgroundColor:
                        Colors.green,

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
                        "Place Order",

                        style: TextStyle(
                          color: Colors.white,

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

            const SizedBox(height: 25),

            // =========================
            // ORDER SUMMARY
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
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  const Text(
                    "Order Summary",

                    style: TextStyle(
                      fontSize: 30,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // ITEMS
                  Column(
                    children:
                    cartItems.map((item) {

                      return Padding(
                        padding:
                        const EdgeInsets.only(
                          bottom: 20,
                        ),

                        child: Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,

                          children: [

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,

                                children: [

                                  Text(
                                    item.product.name,

                                    style:
                                    const TextStyle(
                                      fontSize:
                                      20,
                                    ),
                                  ),

                                  const SizedBox(
                                      height:
                                      5),

                                  Text(
                                    "Qty: ${item.quantity}",

                                    style:
                                    const TextStyle(
                                      color:
                                      Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Text(
                              "Rs. ${(item.product.price * item.quantity).toStringAsFixed(2)}",

                              style:
                              const TextStyle(
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),

                  const Divider(height: 40),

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
                        "Rs. ${subtotal.toStringAsFixed(2)}",

                        style:
                        const TextStyle(
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  // DELIVERY
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,

                    children: [

                      const Text(
                        "Delivery Fee",

                        style: TextStyle(
                          fontSize: 20,
                        ),
                      ),

                      Text(
                        "Rs. ${deliveryFee.toStringAsFixed(2)}",

                        style:
                        const TextStyle(
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),

                  const Divider(height: 40),

                  // TOTAL
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,

                    children: [

                      const Text(
                        "Total",

                        style: TextStyle(
                          fontSize: 26,

                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      Text(
                        "Rs. ${total.toStringAsFixed(2)}",

                        style:
                        const TextStyle(
                          fontSize: 26,

                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ],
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
