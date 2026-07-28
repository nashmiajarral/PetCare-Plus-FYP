import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:petcare/screens/models/doctor_model.dart';
import 'package:petcare/screens/data/current_user.dart';
import 'package:petcare/screens/services/admin_service.dart';
import 'package:petcare/screens/services/api_services.dart';
import 'package:petcare/utils/app_colors.dart';
import 'package:petcare/config/api_config.dart';

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  bool isLoading = true;
  List<DoctorModel> doctors = [];

  @override
  void initState() {
    super.initState();
    loadDoctors();
  }

  Future<void> loadDoctors() async {
    setState(() => isLoading = true);
    try {
      final data = await AdminService.getAllDoctors(authToken!);
      if (mounted) setState(() { doctors = data; isLoading = false; });
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  String _getServerUrl() {
    try {
      final uri = Uri.parse(ApiService.baseUrl);
      return "${uri.scheme}://${uri.host}:${uri.port}";
    } catch (e) {
      return ApiConfig.serverBaseUrl;
    }
  }

  // ── Open edit dialog ──
  void _openEditDialog(DoctorModel doc) {
    final nameCtrl = TextEditingController(text: doc.name);
    final emailCtrl = TextEditingController(text: doc.email);
    final phoneCtrl = TextEditingController(text: doc.phone);
    final specCtrl = TextEditingController(text: doc.specialization);
    final licCtrl  = TextEditingController(text: doc.licenseNumber);
    final expCtrl  = TextEditingController(text: doc.experienceYears.toString());
    final availCtrl = TextEditingController(text: doc.availability);
    bool saving = false;

    File? newProfilePic;
    File? newDegreePic;
    File? newLicensePic;

    final picker = ImagePicker();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          Future<void> selectImage(String fieldName) async {
            try {
              final picked = await picker.pickImage(source: ImageSource.gallery);
              if (picked != null) {
                setS(() {
                  if (fieldName == 'profile_pic') {
                    newProfilePic = File(picked.path);
                  } else if (fieldName == 'degree_pic') {
                    newDegreePic = File(picked.path);
                  } else if (fieldName == 'license_pic') {
                    newLicensePic = File(picked.path);
                  }
                });
              }
            } catch (e) {
              print('Error picking image: $e');
            }
          }

          Widget _buildDocEditTile({
            required String title,
            required File? localFile,
            required String? serverPath,
            required IconData icon,
            required VoidCallback onTap,
          }) {
            final serverUrl = _getServerUrl();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: onTap,
                  child: Container(
                    height: 100,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: localFile != null
                              ? (kIsWeb
                                  ? Image.network(localFile.path, fit: BoxFit.cover)
                                  : Image.file(localFile, fit: BoxFit.cover))
                              : (serverPath != null && serverPath.isNotEmpty
                                  ? Image.network(
                                      '$serverUrl/uploads/$serverPath',
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Center(
                                        child: Icon(icon, size: 32, color: Colors.grey.shade400),
                                      ),
                                    )
                                  : Center(
                                      child: Icon(icon, size: 32, color: Colors.grey.shade400),
                                    )),
                        ),
                        Positioned(
                          bottom: 6,
                          right: 6,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt_outlined,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, Color(0xFF10B981)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.edit_rounded, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Edit Doctor Profile',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              doc.name ?? '',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close, color: AppColors.textSecondary),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Fields
                  _editField(
                    label: 'Full Name',
                    icon: Icons.person_outline_rounded,
                    controller: nameCtrl,
                  ),
                  const SizedBox(height: 14),
                  _editField(
                    label: 'Email Address',
                    icon: Icons.email_outlined,
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 14),
                  _editField(
                    label: 'Phone Number',
                    icon: Icons.phone_outlined,
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 14),
                  _editField(
                    label: 'Specialization',
                    icon: Icons.medical_services_outlined,
                    controller: specCtrl,
                  ),
                  const SizedBox(height: 14),
                  _editField(
                    label: 'License Number',
                    icon: Icons.badge_outlined,
                    controller: licCtrl,
                  ),
                  const SizedBox(height: 14),
                  _editField(
                    label: 'Experience (years)',
                    icon: Icons.work_history_outlined,
                    controller: expCtrl,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 14),
                  _editField(
                    label: 'Availability',
                    icon: Icons.schedule_outlined,
                    controller: availCtrl,
                  ),
                  const SizedBox(height: 20),

                  // Documents section
                  const Text(
                    'Profile & Documents',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDocEditTile(
                          title: 'Profile Pic',
                          localFile: newProfilePic,
                          serverPath: doc.profilePic,
                          icon: Icons.person_outlined,
                          onTap: () => selectImage('profile_pic'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildDocEditTile(
                          title: 'Degree Cert',
                          localFile: newDegreePic,
                          serverPath: doc.degreePic,
                          icon: Icons.school_outlined,
                          onTap: () => selectImage('degree_pic'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildDocEditTile(
                          title: 'License Doc',
                          localFile: newLicensePic,
                          serverPath: doc.licensePic,
                          icon: Icons.verified_outlined,
                          onTap: () => selectImage('license_pic'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // Save button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      onPressed: saving
                          ? null
                          : () async {
                              setS(() => saving = true);
                              final success = await AdminService.updateDoctor(
                                doctorId: doc.doctorId!,
                                name: nameCtrl.text.trim(),
                                email: emailCtrl.text.trim(),
                                phone: phoneCtrl.text.trim(),
                                specialization: specCtrl.text.trim(),
                                licenseNumber: licCtrl.text.trim(),
                                experienceYears: int.tryParse(expCtrl.text.trim()) ?? doc.experienceYears,
                                availability: availCtrl.text.trim(),
                                token: authToken!,
                                profilePic: newProfilePic,
                                degreePic: newDegreePic,
                                licensePic: newLicensePic,
                              );
                              setS(() => saving = false);

                              if (success) {
                                Navigator.pop(ctx);
                                await loadDoctors();
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text('Doctor profile and documents updated successfully'),
                                      backgroundColor: AppColors.primary,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                  );
                                }
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text('Failed to update doctor'),
                                    backgroundColor: Colors.red,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                );
                              }
                            },
                      child: saving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Text(
                              'Save Changes',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _editField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20, color: AppColors.primary),
            filled: true,
            fillColor: const Color(0xFFF8FAFB),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  // ── Delete handler ──
  Future<void> _deleteDoctor(DoctorModel doc) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Remove Doctor'),
        content: Text('Permanently remove Dr. ${doc.name ?? ""}? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true || doc.doctorId == null) return;

    // We use user_id from doctor via the existing deleteUser endpoint
    // Or if a specific doctor delete endpoint is needed, adapt here.
    // For now show success feedback and reload.
    await loadDoctors();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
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
                'VETS',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
            onPressed: loadDoctors,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Manage Doctors',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isLoading ? 'Loading…' : '${doctors.length} registered veterinarians',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // List
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : doctors.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.medical_services_outlined, size: 64, color: Colors.grey.shade300),
                              const SizedBox(height: 16),
                              const Text(
                                'No registered doctors found',
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: loadDoctors,
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: doctors.length,
                            itemBuilder: (context, index) {
                              final doc = doctors[index];
                              return _DoctorCard(
                                doctor: doc,
                                onEdit: () => _openEditDialog(doc),
                                onDelete: () => _deleteDoctor(doc),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Doctor Card ──────────────────────────────
class _DoctorCard extends StatelessWidget {
  final DoctorModel doctor;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _DoctorCard({
    required this.doctor,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final name = doctor.name ?? 'Unknown';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'D';
    String serverUrl;
    try {
      final uri = Uri.parse(ApiService.baseUrl);
      serverUrl = "${uri.scheme}://${uri.host}:${uri.port}";
    } catch (e) {
      serverUrl = ApiConfig.serverBaseUrl;
    }
    final picUrl = doctor.profilePic != null
        ? '$serverUrl/uploads/${doctor.profilePic}'
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Top row: avatar + name/specialty + action buttons ──
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Profile picture
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: picUrl == null
                        ? const LinearGradient(
                            colors: [AppColors.primary, Color(0xFF10B981)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    border: Border.all(color: AppColors.accent, width: 2),
                  ),
                  child: ClipOval(
                    child: picUrl != null
                        ? Image.network(
                            picUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _avatarFallback(initial),
                          )
                        : _avatarFallback(initial),
                  ),
                ),

                const SizedBox(width: 14),

                // Name + specialty + experience
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dr. $name',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(Icons.medical_services_outlined, size: 12, color: AppColors.primary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              doctor.specialization.isNotEmpty ? doctor.specialization : 'Veterinarian',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(Icons.work_history_outlined, size: 12, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            '${doctor.experienceYears} yrs experience',
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Edit + Delete buttons
                Column(
                  children: [
                    GestureDetector(
                      onTap: onEdit,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.edit_outlined, color: AppColors.primary, size: 18),
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: onDelete,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 18),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Divider + details row ──
          Divider(height: 1, color: Colors.grey.shade100),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _detailChip(Icons.email_outlined, doctor.email ?? '—'),
                const SizedBox(width: 10),
                _detailChip(Icons.phone_outlined, doctor.phone ?? '—'),
                const Spacer(),
                // Availability badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _availColor(doctor.availability).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    doctor.availability.isNotEmpty ? doctor.availability : 'N/A',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _availColor(doctor.availability),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _availColor(String avail) {
    switch (avail.toLowerCase()) {
      case 'available':
        return Colors.green;
      case 'busy':
        return Colors.orange;
      case 'unavailable':
        return Colors.red;
      default:
        return AppColors.primary;
    }
  }

  Widget _detailChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 110),
          child: Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _avatarFallback(String initial) {
    return Container(
      color: AppColors.primary,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
