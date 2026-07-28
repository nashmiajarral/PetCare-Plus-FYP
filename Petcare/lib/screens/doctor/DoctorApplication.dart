import 'dart:io';
import 'package:flutter/material.dart';

import 'package:image_picker/image_picker.dart';

import 'package:petcare/screens/dashboard/doctor_dashboard.dart';

import 'package:petcare/screens/data/doctor_req_data.dart';

import 'package:petcare/screens/models/doctor_req_model.dart';

import 'package:petcare/screens/models/user_model.dart';
import 'package:flutter/foundation.dart';
import 'package:petcare/screens/services/api_services.dart';
import 'package:petcare/screens/auth/login_page.dart';
import 'package:petcare/screens/doctor/doctor_wait_page.dart';
import 'package:petcare/screens/data/current_user.dart';
import 'package:petcare/screens/models/doctor_model.dart';

class DoctorApplicationPage extends StatefulWidget {
  final UserModel doctor;

  const DoctorApplicationPage({
    super.key,
    required this.doctor,
  });

  @override
  State<DoctorApplicationPage> createState() =>
      _DoctorApplicationPageState();
}

class _DoctorApplicationPageState
    extends State<DoctorApplicationPage> {

  late TextEditingController
  specializationController;

  late TextEditingController
  licenseController;

  late TextEditingController
  experienceController;

  late TextEditingController
  descriptionController;

  XFile? profileImage;

  XFile? degreeImage;

  XFile? licenseImage;

  final ImagePicker picker =
  ImagePicker();

  @override
  void initState() {
    super.initState();

    specializationController =
        TextEditingController();

    licenseController =
        TextEditingController();

    experienceController =
        TextEditingController();

    descriptionController =
        TextEditingController();
  }

  @override
  void dispose() {

    specializationController
        .dispose();

    licenseController.dispose();

    experienceController.dispose();

    descriptionController
        .dispose();

    super.dispose();
  }

  Future<void> pickImage(
      String type) async {

    final XFile? pickedFile =
    await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile == null) return;

    setState(() {

      if (type == 'profile') {

        profileImage = pickedFile;

      } else if (type ==
          'degree') {

        degreeImage = pickedFile;

      } else if (type ==
          'license') {

        licenseImage = pickedFile;
      }
    });
  }

  Future<void> submitApplication() async {

    if (specializationController.text
        .trim()
        .isEmpty ||
        licenseController.text
            .trim()
            .isEmpty ||
        experienceController.text
            .trim()
            .isEmpty ||
        descriptionController.text
            .trim()
            .isEmpty) {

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

    final request =
    DoctorRequestModel(

      userId: widget.doctor.id,

      doctorName:
      widget.doctor.name,

      email:
      widget.doctor.email,

      phone:
      widget.doctor.phone,

      specialization:
      specializationController.text
          .trim(),

      licenseNumber:
      licenseController.text
          .trim(),

      experienceYears:
      int.tryParse(
        experienceController.text
            .trim(),
      ) ??
          0,

      description:
      descriptionController.text
          .trim(),

      status: "pending",

      profilePic:
      profileImage?.path,

      degreePic:
      degreeImage?.path,

      licensePic:
      licenseImage?.path,
    );
    print("BUTTON CLICKED");

    print("API STARTING");
    final success =
    await ApiService.submitDoctorApplication(
      userId: widget.doctor.id!,
      specialization:
      request.specialization,

      licenseNumber:
      request.licenseNumber,

      experience:
      request.experienceYears,

      description:
      request.description,

      profilePic:
      profileImage,

      degreePic:
      degreeImage,

      licensePic:
      licenseImage,
    );
    print(success);



    if (success) {
      currentDoctorDetails = DoctorModel(
        specialization:
        request.specialization,

        licenseNumber:
        request.licenseNumber,

        experienceYears:
        request.experienceYears,

        availability:
        "Available",

        profilePic:
        request.profilePic,

        degreePic:
        request.degreePic,

        licensePic:
        request.licensePic,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Application Submitted Successfully",
          ),
          backgroundColor: Colors.green,
        ),
      );
      Future.delayed(const Duration(seconds: 1), () {

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const DoctorWaitingPage(),
          ),
        );

      });

    } else {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Application Failed",
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget buildImagePicker({
    required String title,
    required XFile? imageFile,
    required VoidCallback onTap,
  }) {

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,

      children: [

        Text(
          title,

          style: const TextStyle(
            fontWeight:
            FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        GestureDetector(
          onTap: onTap,

          child: Container(
            height: 120,

            width: double.infinity,

            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.grey,
              ),

              borderRadius:
              BorderRadius.circular(
                12,
              ),
            ),

            child: imageFile != null
                ? ClipRRect(
              borderRadius:
              BorderRadius.circular(
                12,
              ),

              child: kIsWeb
                  ? Image.network(
                      imageFile.path,
                      fit: BoxFit.cover,
                    )
                  : Image.file(
                      File(imageFile.path),
                      fit: BoxFit.cover,
                    ),
            )
                : const Center(
              child: Icon(
                Icons.add_a_photo,
                size: 40,
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Doctor Application",
        ),
      ),

      body: SingleChildScrollView(
        padding:
        const EdgeInsets.all(16),

        child: Column(
          children: [

            // NAME
            TextField(
              enabled: false,

              decoration:
              InputDecoration(
                labelText: "Name",

                hintText:
                widget.doctor.name,
              ),
            ),

            const SizedBox(height: 16),

            // EMAIL
            TextField(
              enabled: false,

              decoration:
              InputDecoration(
                labelText: "Email",

                hintText:
                widget.doctor.email,
              ),
            ),

            const SizedBox(height: 16),

            // PHONE
            TextField(
              enabled: false,

              decoration:
              InputDecoration(
                labelText:
                "Phone Number",

                hintText:
                widget.doctor.phone,
              ),
            ),

            const SizedBox(height: 16),

            // SPECIALIZATION
            TextField(
              controller:
              specializationController,

              decoration:
              const InputDecoration(
                labelText:
                "Specialization",
              ),
            ),

            const SizedBox(height: 16),

            // LICENSE NUMBER
            TextField(
              controller:
              licenseController,

              decoration:
              const InputDecoration(
                labelText:
                "License Number",
              ),
            ),

            const SizedBox(height: 16),

            // EXPERIENCE
            TextField(
              controller:
              experienceController,

              keyboardType:
              TextInputType.number,

              decoration:
              const InputDecoration(
                labelText:
                "Experience (Years)",
              ),
            ),

            const SizedBox(height: 16),

            // DESCRIPTION
            TextField(
              controller:
              descriptionController,

              maxLines: 4,

              decoration:
              const InputDecoration(
                labelText:
                "Description",
              ),
            ),

            const SizedBox(height: 24),

            // PROFILE IMAGE
            buildImagePicker(
              title:
              "Profile Picture",

              imageFile:
              profileImage,

              onTap: () =>
                  pickImage(
                    'profile',
                  ),
            ),

            // DEGREE IMAGE
            buildImagePicker(
              title:
              "Degree Picture",

              imageFile:
              degreeImage,

              onTap: () =>
                  pickImage(
                    'degree',
                  ),
            ),

            // LICENSE IMAGE
            buildImagePicker(
              title:
              "License Picture",

              imageFile:
              licenseImage,

              onTap: () =>
                  pickImage(
                    'license',
                  ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,

              height: 50,

              child: ElevatedButton(
                onPressed:
                submitApplication,

                child: const Text(
                  "Submit Application",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
