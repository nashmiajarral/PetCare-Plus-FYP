import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:petcare/utils/app_colors.dart';
import 'package:petcare/screens/data/pet_data.dart';
import 'package:petcare/screens/models/pet_model.dart';
import 'package:petcare/screens/pet/pet_medical_history.dart';
import 'package:petcare/screens/services/pet_service.dart';

class PetProfilePage extends StatefulWidget {
  final Pet pet;
  final int index;

  const PetProfilePage({
    super.key,
    required this.pet,
    required this.index,
  });

  @override
  State<PetProfilePage> createState() => _PetProfilePageState();
}

class _PetProfilePageState extends State<PetProfilePage> {
  late TextEditingController nameController;
  late TextEditingController ageController;
  late TextEditingController breedController;
  String? selectedGender;

  final TextEditingController weightController =
  TextEditingController();
  String? selectedType;
  XFile? profileImage;


  final picker = ImagePicker();

  final petTypes = ["Dog", "Cat", "Bird", "Rabbit", "Other"];

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.pet.name);
    ageController =
        TextEditingController(text: widget.pet.age.toString());
    breedController =
        TextEditingController(text: widget.pet.breed);
    selectedType = widget.pet.type;
  }

  Future<void> pickImage() async {
    final XFile? picked =
    await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        profileImage = picked;
      });
    }
  }


  Future<void> saveChanges() async {

    bool success = await PetService.updatePet(

      petId: widget.pet.petId!,

      name: nameController.text.trim(),

      type: selectedType!,

      breed: breedController.text.trim(),

      age: int.parse(ageController.text.trim()),

      gender: selectedGender ?? 'male',

      weight: double.tryParse(
        weightController.text.trim(),
      ) ?? 0.0,

      imageFile: profileImage,
    );

    if (success) {

      // UPDATE LOCAL LIST ALSO
      petList[widget.index] = Pet(
        petId: widget.pet.petId,
        ownerId: widget.pet.ownerId,

        name: nameController.text.trim(),

        type: selectedType!,

        breed: breedController.text.trim(),

        age: int.parse(ageController.text.trim()),

        gender: selectedGender ?? 'male',

        weight: double.tryParse(
          weightController.text.trim(),
        ) ?? 0.0,

        imageUrl: profileImage?.path,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Pet updated successfully"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);

    } else {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to update pet"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> deletePet() async {

    bool success = await PetService.deletePet(
      widget.pet.petId!,
    );

    if (success) {

      petList.removeAt(widget.index);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Pet deleted successfully"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);

    } else {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to delete pet"),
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
        backgroundColor: AppColors.primary,
        surfaceTintColor: Colors.white,
        elevation: 1,
        title: const Text("Pet Profile",
        style: TextStyle(color: AppColors.white,fontWeight: FontWeight.bold,fontSize: 22),),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // ======================
            // PROFILE IMAGE
            // ======================
            GestureDetector(
              onTap: pickImage,
              child: CircleAvatar(
                radius: 50,
                backgroundImage: profileImage != null
                    ? NetworkImage(profileImage!.path)
                    : null,
                child: profileImage == null
                    ? Icon(Icons.camera_alt)
                    : null,
              )
            ),

            const SizedBox(height: 20),

            // ======================
            // FORM
            // ======================
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Pet Name"),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: selectedType,
              decoration: const InputDecoration(labelText: "Pet Type"),
              items: petTypes
                  .map(
                    (e) => DropdownMenuItem(
                  value: e,
                  child: Text(e),
                ),
              )
                  .toList(),
              onChanged: (value) {
                setState(() => selectedType = value);
              },
            ),
            const SizedBox(height: 12),

            TextField(
              controller: breedController,
              decoration: const InputDecoration(labelText: "Breed"),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Age"),
            ),

            // ======================
// MEDICAL HISTORY
// ======================

            const SizedBox(height: 24),

            Container(
              width: double.infinity,

              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.circular(16),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                  ),
                ],
              ),

              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  const Row(
                    children: [
                      Icon(
                        Icons.medical_services,
                        color: Colors.red,
                      ),

                      SizedBox(width: 8),

                      Text(
                        "Medical History",

                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // MEDICAL HISTORY TILE
                  InkWell(
                    borderRadius:
                    BorderRadius.circular(12),

                    onTap: () {
                      Navigator.push(
                        context,

                        MaterialPageRoute(
                          builder: (context) =>
                              PetMedicalHistoryPage(
                                pet: widget.pet,
                              ),
                        ),
                      );
                    },

                    child: Container(
                      padding:
                      const EdgeInsets.all(14),

                      decoration: BoxDecoration(
                        color:
                        Colors.grey.shade100,

                        borderRadius:
                        BorderRadius.circular(
                          12,
                        ),
                      ),

                      child: const Row(
                        children: [

                          Icon(
                            Icons.history,
                            color: Colors.blue,
                          ),

                          SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              "View Prescription History",

                              style: TextStyle(
                                fontSize: 16,
                                fontWeight:
                                FontWeight.w500,
                              ),
                            ),
                          ),

                          Icon(
                            Icons.arrow_forward_ios,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ======================
            // ACTION BUTTONS
            // ======================
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                    onPressed: saveChanges,
                    child: const Text("Save Changes",
                    style: TextStyle(color: Colors.white),),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: deletePet,
                    child: const Text("Delete Pet",
                    style: TextStyle(color: Colors.white),),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
