import 'package:flutter/material.dart';

import 'package:petcare/utils/app_colors.dart';

import 'package:petcare/screens/data/product_data.dart';

import 'package:petcare/screens/models/product_model.dart';

import 'package:petcare/screens/admin/product_manage/add_product_screen.dart';
import 'package:petcare/screens/admin/product_manage/edit_product_screen.dart';
import 'package:petcare/screens/services/admin_service.dart';

import 'package:petcare/screens/data/current_user.dart';

import 'package:petcare/screens/data/product_data.dart';

class ManageProductsScreen extends StatefulWidget {
  const ManageProductsScreen({super.key});

  @override
  State<ManageProductsScreen> createState() =>
      _ManageProductsScreenState();
}

class _ManageProductsScreenState
    extends State<ManageProductsScreen> {

  bool isLoading = true;
  Future<void> loadProducts() async {

    setState(() {
      isLoading = true;
    });

    await fetchProducts();

    setState(() {
      isLoading = false;
    });
  }
  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  // =========================
  // SEARCH
  // =========================
  final TextEditingController
  searchController =
  TextEditingController();

  // =========================
  // FILTER
  // =========================
  String selectedCategory = "All";

  final List<String> categories = [
    "All",
    "Food",
    "Medicine",
    "Toys",
    "Accessories",
  ];

  // =========================
  // FILTERED PRODUCTS
  // =========================
  List<ProductModel> get filteredProducts {

    return productData.where((product) {

      final matchesSearch =
      product.name
          .toLowerCase()
          .contains(
        searchController.text
            .toLowerCase(),
      );

      final matchesCategory =
      selectedCategory == "All"
          ? true
          : product.category ==
          selectedCategory;

      return matchesSearch &&
          matchesCategory;

    }).toList();
  }

  // =========================
  // DELETE PRODUCT
  // =========================
  Future<void> deleteProduct(
      ProductModel product,
      ) async {

    final success =
    await AdminService
        .deleteProduct(

      product.id!,

      authToken!,
    );

    if (success) {

      setState(() {

        productData.remove(product);
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(

          content:
          Text("Product deleted"),

          backgroundColor:
          Colors.red,
        ),
      );

    } else {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(

          content:
          Text("Delete failed"),

          backgroundColor:
          Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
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
                Icons.arrow_back_ios_new_rounded,
                color: Colors.black87,
                size: 18,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.pets, color: AppColors.primary, size: 22),
            const SizedBox(width: 8),
            const Text(
              'PET',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
            const Text(
              'Care',
              style: TextStyle(
                color: Color(0xFF10B981),
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'SHOP',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),

      // =========================
      // BODY
      // =========================
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // =========================
            // TOP BAR
            // =========================
            isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Manage Products",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AddProductScreen(),
                              ),
                            );
                            setState(() {});
                          },
                          icon: const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 20,
                          ),
                          label: const Text(
                            "Add Product",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Manage Products",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddProductScreen(),
                            ),
                          );
                          setState(() {});
                        },
                        icon: const Icon(
                          Icons.add,
                          color: Colors.white,
                        ),
                        label: const Text(
                          "Add Product",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 18,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ],
                  ),

            const SizedBox(height: 20),

            // =========================
            // SEARCH
            // =========================
            TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: "Search products...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: isMobile ? 12 : 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // =========================
            // FILTERS
            // =========================
            SizedBox(
              height: isMobile ? 40 : 50,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected = selectedCategory == category;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedCategory = category;
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 16 : 22,
                        vertical: isMobile ? 8 : 12,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(
                          category,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: isMobile ? 13 : 15,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // =========================
            // NO PRODUCTS / LOADING
            // =========================
            if (isLoading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else if (filteredProducts.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    "No Products Found",
                    style: TextStyle(
                      fontSize: 18,
                    ),
                  ),
                ),
              )
            else
              // =========================
              // PRODUCT LIST
              // =========================
              Expanded(
                child: ListView.builder(
                  itemCount: filteredProducts.length,
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];

                    return Container(
                      margin: EdgeInsets.only(
                        bottom: isMobile ? 12 : 20,
                      ),
                      padding: EdgeInsets.all(
                        isMobile ? 12 : 20,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          isMobile ? 16 : 22,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // IMAGE
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              isMobile ? 12 : 16,
                            ),
                            child: Image.network(
                              product.image,
                              width: isMobile ? 76 : 90,
                              height: isMobile ? 76 : 90,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: isMobile ? 76 : 90,
                                height: isMobile ? 76 : 90,
                                color: Colors.grey[200],
                                child: Icon(
                                  Icons.image_not_supported,
                                  color: Colors.grey,
                                  size: isMobile ? 30 : 40,
                                ),
                              ),
                            ),
                          ),

                          SizedBox(width: isMobile ? 12 : 18),

                          // INFO
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: isMobile ? 16 : 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "Rs. ${product.price.toStringAsFixed(2)}",
                                  style: TextStyle(
                                    fontSize: isMobile ? 14 : 18,
                                    color: Colors.grey.shade700,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  product.category,
                                  style: TextStyle(
                                    fontSize: isMobile ? 12 : 16,
                                    color: Colors.blueGrey,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Stock: ${product.stock}",
                                  style: TextStyle(
                                    fontSize: isMobile ? 12 : 14,
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // ACTIONS
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // EDIT
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: EdgeInsets.all(isMobile ? 6 : 8),
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => EditProductScreen(
                                        product: product,
                                      ),
                                    ),
                                  );
                                  setState(() {});
                                },
                                icon: Icon(
                                  Icons.edit_rounded,
                                  color: AppColors.primary,
                                  size: isMobile ? 20 : 24,
                                ),
                              ),
                              // DELETE
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: EdgeInsets.all(isMobile ? 6 : 8),
                                onPressed: () async {
                                  await deleteProduct(product);
                                },
                                icon: Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                  size: isMobile ? 20 : 24,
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
          ],
        ),
      ),
    );
  }
}
