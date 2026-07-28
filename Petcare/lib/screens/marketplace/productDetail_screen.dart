import 'package:flutter/material.dart';

import 'package:petcare/utils/app_colors.dart';

import 'package:petcare/screens/models/product_model.dart';

import 'package:petcare/screens/models/cart_model.dart';

import 'package:petcare/screens/data/cart_data.dart';
import 'package:petcare/screens/marketplace/cart_screen.dart';
import 'package:petcare/screens/marketplace/checkout_screen.dart';
import 'package:petcare/screens/services/marketplace_service.dart';
import 'package:petcare/screens/data/current_user.dart';

class ProductDetailScreen extends StatefulWidget {

  final ProductModel product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState
    extends State<ProductDetailScreen> {

  int quantity = 1;
  int cartCount = 0;
  @override
  void initState() {

    super.initState();

    loadCartCount();
  }
  @override
  void didChangeDependencies() {

    super.didChangeDependencies();

    loadCartCount();
  }
  // =========================
  // TOTAL PRICE
  // =========================
  double get totalPrice {

    return widget.product.price * quantity;
  }

  // =========================
  // ADD TO CART
  // =========================
  Future<void> addToCart() async {

    final success =
    await MarketplaceService
        .addToCart(

      widget.product.id!,

      quantity,

      authToken!,
    );

    if (success) {
      await loadCartCount();

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(

          content: Text(
            "${widget.product.name} added to cart",
          ),
        ),
      );

    } else {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(

          content:
          Text("Failed to add to cart"),
        ),
      );
    }
  }
  Future<void> loadCartCount() async {

    final items =
    await MarketplaceService
        .getCartItems(
      authToken!,
    );

    setState(() {

      cartCount = items.length;
    });
  }
  // =========================
  // BUY NOW
  // =========================
  void buyNow() async {

    // CLEAR OLD CART
    cartItems.clear();

    // ADD CURRENT PRODUCT
    cartItems.add(

      CartModel(
        product: widget.product,
        quantity: quantity,
      ),
    );

    await Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) =>
            CheckoutScreen(
              isBuyNow: true,
            )
      ),
    );

    setState(() {});
  }
  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xffF5F6FA),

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
              "Product Details",

              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
          ],
        ),

        // =========================
        // ACTIONS
        // =========================
        actions: [

          Stack(
            children: [

              IconButton(

                onPressed: () async {

    await Navigator.push(
    context,
    MaterialPageRoute(
    builder: (_) => const CartScreen(),
    ),
    );

    await loadCartCount();

    if (mounted) {
    setState(() {});
    }
    },

                icon: const Icon(
                  Icons.shopping_cart_outlined,
                  color: AppColors.primary,
                ),
              ),

              // CART BADGE
              if (cartCount > 0)

                Positioned(
                  right: 8,
                  top: 8,

                  child: Container(

                    padding:
                    const EdgeInsets.all(5),

                    decoration:
                    const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),

                    child: Text(
                     cartCount.toString(),

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(width: 10),
        ],
      ),
      // BODY
      // =========================
      body: SingleChildScrollView(

        padding: const EdgeInsets.all(20),

        child: Container(

          padding: const EdgeInsets.all(20),

          decoration: BoxDecoration(
            color: Colors.white,

            borderRadius:
            BorderRadius.circular(25),
          ),

          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [

              // =========================
              // IMAGE
              // =========================
          ClipRRect(

          borderRadius:
          BorderRadius.circular(25),

          child: Image.network(

            widget.product.image,

            height: 320,
            width: double.infinity,

            fit: BoxFit.contain,

            errorBuilder:
                (context, error, stackTrace) {

              return Container(

                height: 320,

                color: Colors.grey.shade200,

                child: const Icon(
                  Icons.image_not_supported,
                  size: 70,
                  color: Colors.grey,
                ),
              );
            },
          ),
        ),




              const SizedBox(height: 25),

              // CATEGORY
              Container(

                padding:
                const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),

                decoration: BoxDecoration(
                  color: Colors.blue.shade50,

                  borderRadius:
                  BorderRadius.circular(10),
                ),

                child: Text(
                  widget.product.category,

                  style: const TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // PRODUCT NAME
              Text(
                widget.product.name,

                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              // PRICE
              Text(
                "Rs. ${widget.product.price}",

                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              // DESCRIPTION
              Text(
                widget.product.description,

                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 20),

              // STOCK
              Text(
                "In Stock (${widget.product.stock} available)",

                style: const TextStyle(
                  color: Colors.green,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 30),

              // QUANTITY
              const Text(
                "Quantity",

                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              Row(
                children: [

                  // MINUS
                  GestureDetector(
                    onTap: () {

                      if (quantity > 1) {

                        setState(() {
                          quantity--;
                        });
                      }
                    },

                    child: Container(

                      padding:
                      const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,

                        borderRadius:
                        BorderRadius.circular(16),
                      ),

                      child: const Icon(
                        Icons.remove,
                      ),
                    ),
                  ),

                  const SizedBox(width: 25),

                  Text(
                    quantity.toString(),

                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(width: 25),

                  // PLUS
                  GestureDetector(
                    onTap: () {

                      if (quantity <
                          widget.product.stock) {

                        setState(() {
                          quantity++;
                        });
                      }
                    },

                    child: Container(

                      padding:
                      const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,

                        borderRadius:
                        BorderRadius.circular(16),
                      ),

                      child: const Icon(
                        Icons.add,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // TOTAL
              Text(
                "Total: Rs. ${totalPrice.toStringAsFixed(2)}",

                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 30),

              // ADD TO CART
              SizedBox(
                width: double.infinity,

                child: ElevatedButton.icon(

                  onPressed: addToCart,

                  icon: const Icon(
                    Icons.shopping_cart_outlined,
                    color: Colors.white,
                  ),

                  label: const Text(
                    "Add to Cart",

                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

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
                      BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // BUY NOW
              SizedBox(
                width: double.infinity,

                child: ElevatedButton(

                  onPressed: buyNow,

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
                      BorderRadius.circular(18),
                    ),
                  ),

                  child: const Text(
                    "Buy Now",

                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
    ),
    );

  }
}
