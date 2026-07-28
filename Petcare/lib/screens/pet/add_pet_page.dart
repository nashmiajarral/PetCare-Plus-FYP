import 'package:flutter/material.dart';
import 'package:petcare/utils/app_colors.dart';
import 'package:petcare/screens/data/pet_data.dart';
import 'package:petcare/screens/models/pet_model.dart';
import 'package:petcare/widgets/custom_textfield.dart';
import 'package:petcare/widgets/custom_button.dart';
import 'package:petcare/screens/services/pet_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

class AddPetPage extends StatefulWidget {
  const AddPetPage({super.key});

  @override
  State<AddPetPage> createState() => _AddPetPageState();
}

class _AddPetPageState extends State<AddPetPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController breedController = TextEditingController();
  final TextEditingController weightController =
  TextEditingController();

  String? selectedGender;

  String? selectedType;

  final List<String> petTypes = ["Dog", "Cat", "Bird", "Other"];

  XFile? selectedImage;
  Uint8List? selectedImageBytes;
  final ImagePicker _picker = ImagePicker();

  Future<void> pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        selectedImage = picked;
        selectedImageBytes = bytes;
      });
    }
  }

  void showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.camera),
            title: const Text("Take Photo"),
            onTap: () {
              Navigator.pop(context);
              pickImage(ImageSource.camera);
            },
          ),
          ListTile(
            leading: const Icon(Icons.image),
            title: const Text("Choose from Gallery"),
            onTap: () {
              Navigator.pop(context);
              pickImage(ImageSource.gallery);
            },
          ),
        ],
      ),
    );
  }

  Future<void> addPet() async {

    if (!_formKey.currentState!.validate()) {
      return;
    }

    bool success = await PetService.addPet(
      name: nameController.text.trim(),

      type: selectedType!,

      breed: breedController.text.trim(),

      age: int.parse(ageController.text.trim()),

      gender: selectedGender!,

      weight: double.parse(
        weightController.text.trim(),
      ),
      imageFile: selectedImage,
    );

    if (success) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Pet added successfully"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);

    } else {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to add pet"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
          backgroundColor: AppColors.primaryLight,
          surfaceTintColor: AppColors.white,
          elevation: 1,
          title: const Text("Add Pet",style: TextStyle(color: AppColors.white,fontWeight: FontWeight.bold,fontSize: 22),),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Text(
                      "Pet Information",
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 20),

                    GestureDetector(
                      onTap: showImageOptions,
                      child: CircleAvatar(
                        radius: 55,
                        backgroundColor: AppColors.primary.withOpacity(0.08),
                        backgroundImage: selectedImageBytes != null
                            ? MemoryImage(selectedImageBytes!)
                            : null,
                        child: selectedImageBytes == null
                            ? const Icon(
                                Icons.camera_alt_outlined,
                                size: 36,
                                color: AppColors.primary,
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      selectedImageBytes == null ? "Add Photo" : "Change Photo",
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // PET NAME
                    CustomTextField(
                      controller: nameController,
                      label: "Pet Name",
                      icon: Icons.pets,
                      validator: (value) =>
                      value!.isEmpty ? "Enter pet name" : null,
                    ),
                    const SizedBox(height: 16),

                    // PET TYPE
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: "Pet Type",
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      value: selectedType,
                      items: petTypes
                          .map(
                            (type) => DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        ),
                      )
                          .toList(),
                      onChanged: (value) {
                        setState(() => selectedType = value);
                      },
                      validator: (value) =>
                      value == null ? "Select pet type" : null,
                    ),
                    const SizedBox(height: 16),

                    // BREED
                    CustomTextField(
                      controller: breedController,
                      label: "Breed",
                      icon: Icons.info_outline,
                      validator: (value) =>
                      value!.isEmpty ? "Enter breed" : null,
                    ),
                    const SizedBox(height: 16),

                    // AGE
                    CustomTextField(
                      controller: ageController,
                      label: "Age",
                      icon: Icons.calendar_today_outlined,
                      keyboardType: TextInputType.number,
                      validator: (value) =>
                      value!.isEmpty ? "Enter age" : null,
                    ),
                    const SizedBox(height: 24),

                    // GENDER
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: "Gender",
                        prefixIcon: Icon(Icons.male_outlined),
                      ),
                      value: selectedGender,
                      items: ['male', 'female']
                          .map(
                            (gender) => DropdownMenuItem(
                          value: gender,
                          child: Text(
                            gender[0].toUpperCase() + gender.substring(1),
                          ),
                        ),
                      )
                          .toList(),
                      onChanged: (value) {
                        setState(() => selectedGender = value);
                      },
                      validator: (value) =>
                      value == null ? "Select gender" : null,
                    ),

                    const SizedBox(height: 16),

// WEIGHT
                    CustomTextField(
                      controller: weightController,
                      label: "Weight (kg)",
                      icon: Icons.monitor_weight_outlined,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Enter weight";
                        }

                        if (double.tryParse(value) == null) {
                          return "Enter valid weight";
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 24),

                    // SUBMIT
                    PrimaryButton(
                      text: "Add Pet",
                      onPressed: addPet,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
