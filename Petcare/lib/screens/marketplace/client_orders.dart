import 'package:flutter/material.dart';

import 'package:petcare/utils/app_colors.dart';

import 'package:petcare/screens/data/order_data.dart';

import 'package:petcare/screens/data/cart_data.dart';
import 'package:petcare/screens/services/marketplace_service.dart';

import 'package:petcare/screens/data/order_data.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() =>
      _MyOrdersScreenState();
}

class _MyOrdersScreenState
    extends State<MyOrdersScreen> {
  bool showCurrentOrders = true;
  @override
  void initState() {

    super.initState();

    loadOrders();
  }

  Future<void> loadOrders() async {

    final fetchedOrders =
    await MarketplaceService
        .getMyOrders();

    setState(() {

      orders = fetchedOrders;
    });
  }

  // =========================
  // CURRENT ORDERS
  // =========================
  List get currentOrders {
    return orders.where((order) {
      final s = order.status.toLowerCase();
      return s != "delivered" && s != "cancelled";
    }).toList();
  }

  // =========================
  // HISTORY ORDERS
  // =========================
  List get historyOrders {
    return orders.where((order) {
      final s = order.status.toLowerCase();
      return s == "delivered" || s == "cancelled";
    }).toList();
  }

  // =========================
  // REORDER
  // =========================
  void reorder(order) {
    for (var item in order.items) {
      cartItems.add(item);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Products added to cart"),
      ),
    );
  }

  // =========================
  // STATUS COLOR
  // =========================
  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "placed":
        return Colors.blue;
      case "packaged":
        return Colors.orange;
      case "shipped":
        return Colors.purple;
      case "delivered":
        return Colors.green;
      case "cancelled":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // =========================
  // PROGRESS VALUE
  // =========================
  double getProgress(String status) {
    switch (status.toLowerCase()) {
      case "placed":
        return 0.25;
      case "packaged":
        return 0.5;
      case "shipped":
        return 0.75;
      case "delivered":
        return 1.0;
      default:
        return 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    final displayOrders =
    showCurrentOrders
        ? currentOrders
        : historyOrders;

    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),

      // =========================
      // APPBAR
      // =========================
      appBar: AppBar(
        backgroundColor: AppColors.scaffoldBackground,
        surfaceTintColor: Colors.white,
        elevation: 1,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Row(
          children: [
            IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.black,
                size: 18,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.pets,
              color: AppColors.primary,
              size: 20,
            ),
            const SizedBox(width: 6),
            const Text(
              "My Orders",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),

      // =========================
      // BODY
      // =========================
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 20),
        child: Column(
          children: [
            // =========================
            // TABS
            // =========================
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        showCurrentOrders = true;
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        vertical: isMobile ? 12 : 18,
                      ),
                      decoration: BoxDecoration(
                        color: showCurrentOrders
                            ? AppColors.primary
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(
                          "Current (${currentOrders.length})",
                          style: TextStyle(
                            color: showCurrentOrders ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: isMobile ? 14 : 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: isMobile ? 10 : 15),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        showCurrentOrders = false;
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        vertical: isMobile ? 12 : 18,
                      ),
                      decoration: BoxDecoration(
                        color: !showCurrentOrders
                            ? AppColors.primary
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(
                          "History (${historyOrders.length})",
                          style: TextStyle(
                            color: !showCurrentOrders ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: isMobile ? 14 : 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: isMobile ? 16 : 25),

            // =========================
            // NO ORDERS
            // =========================
            if (displayOrders.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    "No Orders Found",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ),
              )
            else
              // =========================
              // ORDERS
              // =========================
              Expanded(
                child: ListView.builder(
                  itemCount: displayOrders.length,
                  itemBuilder: (context, index) {
                    final order = displayOrders[index];

                    return Container(
                      margin: EdgeInsets.only(
                        bottom: isMobile ? 16 : 25,
                      ),
                      padding: EdgeInsets.all(isMobile ? 14 : 22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          isMobile ? 16 : 25,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // TOP
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Order #${order.id}",
                                    style: TextStyle(
                                      fontSize: isMobile ? 16 : 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${DateTime.parse(order.orderDate).day}/"
                                        "${DateTime.parse(order.orderDate).month}/"
                                        "${DateTime.parse(order.orderDate).year}",
                                    style: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: isMobile ? 12 : 15,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isMobile ? 12 : 16,
                                  vertical: isMobile ? 6 : 10,
                                ),
                                decoration: BoxDecoration(
                                  color: getStatusColor(order.status).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  order.status,
                                  style: TextStyle(
                                    color: getStatusColor(order.status),
                                    fontWeight: FontWeight.bold,
                                    fontSize: isMobile ? 12 : 16,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          Divider(height: isMobile ? 24 : 40),

                          // ITEMS TITLE
                          Text(
                            "Items",
                            style: TextStyle(
                              fontSize: isMobile ? 14 : 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 12),

                          // ITEMS
                          Column(
                            children: order.items.map<Widget>((item) {
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: 8,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        "${item.product.name} x ${item.quantity}",
                                        style: TextStyle(
                                          fontSize: isMobile ? 13 : 16,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      "Rs. ${(item.product.price * item.quantity).toStringAsFixed(2)}",
                                      style: TextStyle(
                                        fontSize: isMobile ? 13 : 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 10),

                          // TOTAL
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Total",
                                style: TextStyle(
                                  fontSize: isMobile ? 15 : 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                "Rs. ${order.total.toStringAsFixed(2)}",
                                style: TextStyle(
                                  fontSize: isMobile ? 15 : 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),

                          Divider(height: isMobile ? 24 : 40),

                          // TRACKING BOX
                          Container(
                            padding: EdgeInsets.all(isMobile ? 12 : 18),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.grey.shade100),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Tracking Number",
                                      style: TextStyle(
                                        fontSize: isMobile ? 13 : 15,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    Text(
                                      order.trackingNumber,
                                      style: TextStyle(
                                        fontSize: isMobile ? 13 : 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Estimated Delivery",
                                      style: TextStyle(
                                        fontSize: isMobile ? 13 : 15,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    Text(
                                      order.estimatedDelivery,
                                      style: TextStyle(
                                        fontSize: isMobile ? 13 : 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // ORDER PROGRESS
                          if (showCurrentOrders) ...[
                            SizedBox(height: isMobile ? 16 : 24),
                            Text(
                              "Order Progress",
                              style: TextStyle(
                                fontSize: isMobile ? 14 : 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                              value: getProgress(order.status),
                              minHeight: isMobile ? 8 : 12,
                              backgroundColor: Colors.grey.shade200,
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("Placed", style: TextStyle(fontSize: isMobile ? 9 : 11, fontWeight: FontWeight.w500)),
                                Text("Packaged", style: TextStyle(fontSize: isMobile ? 9 : 11, fontWeight: FontWeight.w500)),
                                Text("Shipped", style: TextStyle(fontSize: isMobile ? 9 : 11, fontWeight: FontWeight.w500)),
                                Text("Delivered", style: TextStyle(fontSize: isMobile ? 9 : 11, fontWeight: FontWeight.w500)),
                              ],
                            ),
                          ],

                          // REORDER
                          if (!showCurrentOrders) ...[
                            SizedBox(height: isMobile ? 16 : 24),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  reorder(order);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  padding: EdgeInsets.symmetric(
                                    vertical: isMobile ? 12 : 18,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  "Reorder",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isMobile ? 14 : 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
