import 'dart:io';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:petcare/screens/dashboard/doctor_dashboard.dart';
import 'package:petcare/screens/models/user_model.dart';
import 'package:petcare/screens/models/doctor_model.dart';
import 'package:petcare/screens/services/doctor_profile_service.dart';
import 'package:petcare/screens/data/current_user.dart';
import 'package:petcare/utils/app_colors.dart';
import 'package:petcare/screens/services/api_services.dart';
import 'package:petcare/config/api_config.dart';

class DoctorDetailPage extends StatefulWidget {
  final UserModel doctor;
  final DoctorModel? doctorDetails;

  const DoctorDetailPage({
    super.key,
    required this.doctor,
    required this.doctorDetails,
  });

  @override
  State<DoctorDetailPage> createState() => _DoctorDetailPageState();
}

class _DoctorDetailPageState extends State<DoctorDetailPage> {
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController specializationController;
  late TextEditingController licenseController;
  late TextEditingController experienceController;
  late TextEditingController availabilityController;

  File? profileImage;
  final ImagePicker picker = ImagePicker();
  DoctorModel? doctorDetails;

  List<String> _selectedSlots = [];

  final List<Map<String, String>> _allAvailableSlots = const [
    {'label': '9:00 AM - 10:00 AM',  'value': '09:00:00'},
    {'label': '10:00 AM - 11:00 AM', 'value': '10:00:00'},
    {'label': '11:00 AM - 12:00 PM', 'value': '11:00:00'},
    {'label': '12:00 PM - 1:00 PM',  'value': '12:00:00'},
    {'label': '1:00 PM - 2:00 PM',   'value': '13:00:00'},
    {'label': '2:00 PM - 3:00 PM',   'value': '14:00:00'},
    {'label': '3:00 PM - 4:00 PM',   'value': '15:00:00'},
    {'label': '4:00 PM - 5:00 PM',   'value': '16:00:00'},
    {'label': '5:00 PM - 6:00 PM',   'value': '17:00:00'},
  ];

  void _initAvailability() {
    final raw = widget.doctorDetails?.availability ?? '';
    if (raw.startsWith('[')) {
      try {
        final List decoded = jsonDecode(raw);
        _selectedSlots = decoded.map((e) => e.toString()).toList();
      } catch (_) {}
    } else if (raw.isNotEmpty) {
      _selectedSlots = raw.split(',');
    }
  }

  @override
  void initState() {
    super.initState();
    _initAvailability();

    nameController = TextEditingController(
      text: widget.doctorDetails?.name ?? widget.doctor.name ?? '',
    );
    emailController = TextEditingController(
      text: widget.doctorDetails?.email ?? widget.doctor.email ?? '',
    );
    phoneController = TextEditingController(
      text: widget.doctorDetails?.phone ?? widget.doctor.phone ?? '',
    );
    specializationController = TextEditingController(
      text: widget.doctorDetails?.specialization ?? '',
    );
    licenseController = TextEditingController(
      text: widget.doctorDetails?.licenseNumber ?? '',
    );
    experienceController = TextEditingController(
      text: widget.doctorDetails?.experienceYears.toString() ?? '0',
    );
    availabilityController = TextEditingController(
      text: widget.doctorDetails?.availability ?? '',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    specializationController.dispose();
    licenseController.dispose();
    experienceController.dispose();
    availabilityController.dispose();
    super.dispose();
  }

  Future<void> pickImage(String type) async {
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile == null) return;

    setState(() {
      if (type == 'profile') {
        profileImage = File(pickedFile.path);
      }
    });
  }

  void saveAndGoToDashboard() async {
    // USER MODEL DATA
    widget.doctor.name = nameController.text.trim();
    widget.doctor.email = emailController.text.trim();
    widget.doctor.phone = phoneController.text.trim();

    // DOCTOR MODEL DATA
    doctorDetails = DoctorModel(
      specialization: specializationController.text.trim(),
      licenseNumber: licenseController.text.trim(),
      experienceYears: int.tryParse(experienceController.text.trim()) ?? 0,
      availability: availabilityController.text.trim(),
      profilePic: profileImage?.path ?? widget.doctorDetails?.profilePic,
      degreePic: widget.doctorDetails?.degreePic,
      licensePic: widget.doctorDetails?.licensePic,
    );

    final success = await ProfileService.updateDoctorProfile(
      fullName: nameController.text.trim(),
      phone: phoneController.text.trim(),
      specialization: specializationController.text.trim(),
      licenseNumber: licenseController.text.trim(),
      experienceYears: int.tryParse(experienceController.text.trim()) ?? 0,
      availability: availabilityController.text.trim(),
      profileImage: profileImage,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profile picture updated successfully!"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to update profile picture."),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => DoctorDashboard(),
      ),
    );
  }

  String _getServerUrl() {
    try {
      final uri = Uri.parse(ApiService.baseUrl);
      return "${uri.scheme}://${uri.host}:${uri.port}";
    } catch (e) {
      return ApiConfig.serverBaseUrl;
    }
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isNotEmpty ? value : 'Not Specified',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailabilityEditor() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.calendar_month_rounded, color: AppColors.primary, size: 20),
              SizedBox(width: 8),
              Text(
                "My Slot Availability",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            "Toggle daily time slots to configure when clients can book appointments with you:",
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _allAvailableSlots.map((slot) {
              final val = slot['value']!;
              final label = slot['label']!;
              final isSelected = _selectedSlots.contains(val);
              return FilterChip(
                label: Text(label),
                selected: isSelected,
                selectedColor: AppColors.primary.withOpacity(0.15),
                checkmarkColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.primary : Colors.grey.shade700,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
                backgroundColor: const Color(0xFFF8F9FC),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(
                    color: isSelected ? AppColors.primary : Colors.grey.shade200,
                  ),
                ),
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedSlots.add(val);
                    } else {
                      _selectedSlots.remove(val);
                    }
                    availabilityController.text = jsonEncode(_selectedSlots);
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  void _showZoomableImage(BuildContext context, {String? imageUrl, File? imageFile, required String title}) {
    if ((imageUrl == null || imageUrl.isEmpty) && imageFile == null) return;
    final serverUrl = _getServerUrl();
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: InteractiveViewer(
                  panEnabled: true,
                  boundaryMargin: const EdgeInsets.all(20),
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: imageFile != null
                      ? (kIsWeb
                          ? Image.network(imageFile.path, fit: BoxFit.contain)
                          : Image.file(imageFile, fit: BoxFit.contain))
                      : Image.network(
                          '$serverUrl/uploads/$imageUrl',
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(Icons.broken_image, size: 64, color: Colors.white),
                          ),
                        ),
                ),
              ),
              Positioned(
                top: 40,
                right: 20,
                child: CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
              Positioned(
                top: 48,
                left: 20,
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        offset: Offset(0, 1),
                        blurRadius: 4.0,
                        color: Colors.black87,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDocumentPreview({
    required String title,
    required String? imageUrl,
  }) {
    final serverUrl = _getServerUrl();
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: GestureDetector(
        onTap: imageUrl != null && imageUrl.isNotEmpty
            ? () => _showZoomableImage(context, imageUrl: imageUrl, title: title)
            : null,
        child: Container(
          width: 160,
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.verified, color: Colors.green, size: 16),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                height: 90,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: imageUrl != null && imageUrl.isNotEmpty
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              '$serverUrl/uploads/$imageUrl',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Center(
                                child: Icon(Icons.description, size: 36, color: Colors.grey),
                              ),
                            ),
                            Positioned(
                              bottom: 4,
                              right: 4,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Icon(
                                  Icons.zoom_in,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                            ),
                          ],
                        )
                      : const Center(
                          child: Icon(Icons.description, size: 36, color: Colors.grey),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final serverUrl = _getServerUrl();
    final profilePic = widget.doctorDetails?.profilePic;
    final spec = widget.doctorDetails?.specialization ?? 'General Vet';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Edit Profile"),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: AppColors.primary),
        titleTextStyle: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          fontFamily: "Poppins",
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          children: [
            // PROFILE PICTURE EDIT SECTION
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 130,
                        height: 130,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primary, width: 3.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: GestureDetector(
                          onTap: () {
                            if (profileImage != null) {
                              _showZoomableImage(context, imageFile: profileImage, title: "Profile Picture");
                            } else if (profilePic != null && profilePic.isNotEmpty) {
                              _showZoomableImage(context, imageUrl: profilePic, title: "Profile Picture");
                            }
                          },
                          child: Tooltip(
                            message: "Tap to zoom profile picture",
                            child: ClipOval(
                              child: profileImage != null
                                  ? Image.file(
                                      profileImage!,
                                      fit: BoxFit.cover,
                                    )
                                  : (profilePic != null && profilePic.isNotEmpty
                                      ? Image.network(
                                          '$serverUrl/uploads/$profilePic',
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => const Icon(
                                            Icons.person,
                                            size: 60,
                                            color: AppColors.primary,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.person,
                                          size: 60,
                                          color: AppColors.primary,
                                        )),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => pickImage('profile'),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.doctorDetails?.name ?? widget.doctor.name ?? 'Doctor Name',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      spec,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Tap camera icon to change profile picture",
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // PROFESSIONAL DETAILS CARD (READ-ONLY)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Professional Info",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary.withOpacity(0.85),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              color: Colors.white,
              elevation: 3,
              shadowColor: Colors.black.withOpacity(0.06),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildInfoTile(
                      icon: Icons.email_outlined,
                      label: "Email Address",
                      value: widget.doctorDetails?.email ?? widget.doctor.email ?? '',
                    ),
                    const Divider(height: 1),
                    _buildInfoTile(
                      icon: Icons.phone_outlined,
                      label: "Phone Number",
                      value: widget.doctorDetails?.phone ?? widget.doctor.phone ?? '',
                    ),
                    const Divider(height: 1),
                    _buildInfoTile(
                      icon: Icons.badge_outlined,
                      label: "License Number",
                      value: widget.doctorDetails?.licenseNumber ?? '',
                    ),
                    const Divider(height: 1),
                    _buildInfoTile(
                      icon: Icons.history_edu_outlined,
                      label: "Years of Experience",
                      value: "${widget.doctorDetails?.experienceYears ?? 0} Years",
                    ),
                    const Divider(height: 1),
                    _buildInfoTile(
                      icon: Icons.access_time_outlined,
                      label: "Availability Hours",
                      value: widget.doctorDetails?.availability ?? '',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildAvailabilityEditor(),
            const SizedBox(height: 24),

            // VERIFIED DOCUMENTS SECTION (READ-ONLY)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Verified Documents",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary.withOpacity(0.85),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: _buildDocumentPreview(
                    title: "Degree Document",
                    imageUrl: widget.doctorDetails?.degreePic,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDocumentPreview(
                    title: "License Document",
                    imageUrl: widget.doctorDetails?.licensePic,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 36),

            // SAVE PROFILE PICTURE BUTTON
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 2,
                ),
                onPressed: saveAndGoToDashboard,
                child: const Text(
                  "Save Profile Picture",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
