import 'package:flutter/material.dart';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import 'package:http/http.dart'
as http;

import 'package:petcare/utils/app_colors.dart';

import 'package:petcare/screens/data/product_data.dart';

import 'package:petcare/screens/models/product_model.dart';
import 'package:petcare/screens/services/admin_service.dart';

import 'package:petcare/screens/data/current_user.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() =>
      _AddProductScreenState();
}

class _AddProductScreenState
    extends State<AddProductScreen> {
  Uint8List? selectedImageBytes;
  String? selectedImageName;

  // =========================
  // CONTROLLERS
  // =========================
  final TextEditingController
  nameController =
  TextEditingController();

  final TextEditingController
  priceController =
  TextEditingController();

  final TextEditingController
  stockController =
  TextEditingController();

  final TextEditingController
  imageController =
  TextEditingController();

  final TextEditingController
  descriptionController =
  TextEditingController();

  // =========================
  // CATEGORY
  // =========================
  String selectedCategory = "Food";

  final List<String> categories = [
    "Food",
    "Medicine",
    "Toys",
    "Accessories",
  ];

  Future<void> pickImage() async {

    final picker =
    ImagePicker();

    final pickedFile =
    await picker.pickImage(

      source:
      ImageSource.gallery,
    );

    if (pickedFile != null) {

      final bytes =
      await pickedFile.readAsBytes();

      setState(() {

        selectedImageBytes =
            bytes;

        selectedImageName =
            pickedFile.name;
      });
    }
  }

  // =========================
  // ADD PRODUCT
  // =========================
  Future<void> addProduct() async {

    // VALIDATION
    if (nameController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        stockController.text.trim().isEmpty ||
        selectedImageBytes == null ||
        descriptionController.text.trim().isEmpty) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(

          content:
          Text("Please fill all fields"),

          backgroundColor:
          Colors.red,
        ),
      );

      return;
    }

    int categoryId = 1;
    if (selectedCategory == "Medicine") {
      categoryId = 2;
    } else if (selectedCategory == "Accessories") {
      categoryId = 3;
    } else if (selectedCategory == "Toys") {
      categoryId = 4;
    }

    // CREATE PRODUCT
    final product = ProductModel(

      categoryId: categoryId,

      name:
      nameController.text.trim(),

      category:
      selectedCategory,

      price:
      double.parse(
        priceController.text.trim(),
      ),

      stock:
      int.parse(
        stockController.text.trim(),
      ),

      image: '',

      description:
      descriptionController.text.trim(),
    );

    // 🔥 BACKEND API
    final success =
    await AdminService.addProduct(

      product,

      selectedImageBytes!,

      selectedImageName!,

      authToken!,
    );

    if (success) {

      // 🔥 REFRESH PRODUCTS
      await fetchProducts();

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(

          content:
          Text(
            "Product added successfully",
          ),

          backgroundColor:
          Colors.green,
        ),
      );

      Navigator.pop(context);

    } else {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(

          content:
          Text("Failed to add product"),

          backgroundColor:
          Colors.red,
        ),
      );
    }
  }

  // =========================
  // INPUT FIELD
  // =========================
  Widget buildField({
    required String title,
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool isMobile = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isMobile ? 15 : 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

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
            const SizedBox(width: 6),
            const Icon(
              Icons.pets,
              color: AppColors.primary,
              size: 20,
            ),
            const SizedBox(width: 8),
            const Text(
              "PetCare+ Admin",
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
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 12 : 20),
        child: Container(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(isMobile ? 18 : 28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =========================
              // TITLE
              // =========================
              Text(
                "Add New Product",
                style: TextStyle(
                  fontSize: isMobile ? 22 : 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 25),

              // =========================
              // PRODUCT NAME
              // =========================
              buildField(
                title: "Product Name",
                hint: "Enter product name",
                controller: nameController,
                isMobile: isMobile,
              ),
              const SizedBox(height: 20),

              // =========================
              // PRICE
              // =========================
              buildField(
                title: "Price",
                hint: "Enter price",
                controller: priceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                isMobile: isMobile,
              ),
              const SizedBox(height: 20),

              // =========================
              // CATEGORY
              // =========================
              Text(
                "Category",
                style: TextStyle(
                  fontSize: isMobile ? 15 : 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.grey.shade300,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedCategory,
                    isExpanded: true,
                    dropdownColor: Colors.white,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
                    items: categories.map((e) {
                      return DropdownMenuItem(
                        value: e,
                        child: Text(e),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedCategory = value!;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // =========================
              // STOCK
              // =========================
              buildField(
                title: "Stock Quantity",
                hint: "Enter stock quantity",
                controller: stockController,
                keyboardType: TextInputType.number,
                isMobile: isMobile,
              ),
              const SizedBox(height: 20),

              // =========================
              // PRODUCT IMAGE
              // =========================
              Text(
                "Product Image",
                style: TextStyle(
                  fontSize: isMobile ? 15 : 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: pickImage,
                child: Container(
                  height: isMobile ? 140 : 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.grey.shade300,
                    ),
                  ),
                  child: selectedImageBytes != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.memory(
                            selectedImageBytes!,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.image_outlined,
                              size: isMobile ? 40 : 50,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Tap to select image",
                              style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 20),

              // =========================
              // DESCRIPTION
              // =========================
              buildField(
                title: "Description",
                hint: "Enter product description",
                controller: descriptionController,
                maxLines: 4,
                isMobile: isMobile,
              ),
              const SizedBox(height: 30),

              // =========================
              // BUTTONS
              // =========================
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: addProduct,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          "Add Product",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isMobile ? 14 : 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade200,
                          foregroundColor: Colors.black87,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          "Cancel",
                          style: TextStyle(
                            fontSize: isMobile ? 14 : 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
