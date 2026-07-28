import 'dart:io';

import 'package:flutter/material.dart';
import 'package:petcare/screens/data/doctor_req_data.dart';
import 'package:petcare/screens/models/doctor_req_model.dart';
import 'package:petcare/screens/data/doctor_data.dart';
import 'package:flutter/foundation.dart';
import 'package:petcare/screens/models/doctor_model.dart';
import 'package:petcare/screens/services/api_services.dart';
import 'package:petcare/utils/app_colors.dart';
import 'package:petcare/config/api_config.dart';

// ─────────────────────────────────────────────
// DOCTOR REQUESTS LIST PAGE  (summary cards)
// ─────────────────────────────────────────────

class DoctorRequestsManagePage extends StatefulWidget {
  const DoctorRequestsManagePage({super.key});

  @override
  State<DoctorRequestsManagePage> createState() =>
      _DoctorRequestsManagePageState();
}

class _DoctorRequestsManagePageState extends State<DoctorRequestsManagePage> {
  bool isLoading = true;

  String _getServerUrl() {
    try {
      final uri = Uri.parse(ApiService.baseUrl);
      return "${uri.scheme}://${uri.host}:${uri.port}";
    } catch (e) {
      return ApiConfig.serverBaseUrl;
    }
  }

  @override
  void initState() {
    super.initState();
    loadRequests();
  }

  Future<void> loadRequests() async {
    setState(() => isLoading = true);

    final data = await ApiService.getDoctorRequests();

    setState(() {
      doctorRequestList = data
          .map<DoctorRequestModel>(
            (e) => DoctorRequestModel.fromJson(e),
          )
          .toList();
      isLoading = false;
    });
  }

  // ── Status badge color helper ──
  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return AppColors.success;
      case 'rejected':
        return AppColors.error;
      default:
        return AppColors.warning;
    }
  }

  IconData _statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Icons.check_circle_rounded;
      case 'rejected':
        return Icons.cancel_rounded;
      default:
        return Icons.hourglass_top_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Doctor Requests"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : doctorRequestList.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.medical_information_outlined,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "No Doctor Requests",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadRequests,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: doctorRequestList.length,
                    itemBuilder: (context, index) {
                      final request = doctorRequestList[index];

                      return GestureDetector(
                        onTap: () async {
                          // Navigate to detail page and reload on return
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DoctorRequestDetailPage(
                                request: request,
                              ),
                            ),
                          );
                          loadRequests();
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                // ── Avatar ──
                                CircleAvatar(
                                  radius: 28,
                                  backgroundColor: AppColors.accent,
                                  backgroundImage: request.profilePic != null
                                      ? NetworkImage(
                                          '${_getServerUrl()}/uploads/${request.profilePic}',
                                        )
                                      : null,
                                  child: request.profilePic == null
                                      ? Text(
                                          request.doctorName.isNotEmpty
                                              ? request.doctorName[0]
                                                  .toUpperCase()
                                              : "D",
                                          style: const TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.primary,
                                          ),
                                        )
                                      : null,
                                ),

                                const SizedBox(width: 14),

                                // ── Info ──
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        request.doctorName,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        request.specialization,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.textSecondary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "${request.experienceYears} yrs experience",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(width: 8),

                                // ── Status badge ──
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _statusColor(request.status)
                                        .withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _statusIcon(request.status),
                                        size: 14,
                                        color: _statusColor(request.status),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        request.status[0].toUpperCase() +
                                            request.status.substring(1),
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: _statusColor(request.status),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(width: 4),

                                // ── Chevron ──
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: Colors.grey.shade400,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

// ─────────────────────────────────────────────
// DOCTOR REQUEST DETAIL PAGE
// ─────────────────────────────────────────────

class DoctorRequestDetailPage extends StatefulWidget {
  final DoctorRequestModel request;

  const DoctorRequestDetailPage({
    super.key,
    required this.request,
  });

  @override
  State<DoctorRequestDetailPage> createState() =>
      _DoctorRequestDetailPageState();
}

class _DoctorRequestDetailPageState extends State<DoctorRequestDetailPage> {
  late DoctorRequestModel request;
  bool isProcessing = false;

  @override
  void initState() {
    super.initState();
    request = widget.request;
  }

  String _getServerUrl() {
    try {
      final uri = Uri.parse(ApiService.baseUrl);
      return "${uri.scheme}://${uri.host}:${uri.port}";
    } catch (e) {
      return ApiConfig.serverBaseUrl;
    }
  }

  void _showZoomableImage(BuildContext context, String? imagePath, String title) {
    if (imagePath == null) return;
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
                  child: Image.network(
                    '$serverUrl/uploads/$imagePath',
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

  // ── Status helpers ──
  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return AppColors.success;
      case 'rejected':
        return AppColors.error;
      default:
        return AppColors.warning;
    }
  }

  String _statusLabel(String status) {
    return status[0].toUpperCase() + status.substring(1);
  }

  // ── Image section builder ──
  Widget _buildImageSection({
    required String title,
    required String? imagePath,
    required IconData icon,
  }) {
    final serverUrl = _getServerUrl();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: imagePath != null ? () => _showZoomableImage(context, imagePath, title) : null,
          child: Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.grey.shade300,
              ),
              color: Colors.grey.shade50,
            ),
            child: imagePath != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          '$serverUrl/uploads/$imagePath',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(Icons.broken_image, size: 48, color: Colors.grey),
                          ),
                        ),
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.zoom_in_rounded, color: Colors.white, size: 14),
                                SizedBox(width: 4),
                                Text(
                                  "Tap to zoom",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.image_not_supported_outlined,
                          size: 36,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "No Image Provided",
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // ── Detail row builder ──
  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Approve handler ──
  Future<void> _handleApprove() async {
    setState(() => isProcessing = true);

    final success = await ApiService.approveDoctor(
      request.requestId!,
    );

    setState(() => isProcessing = false);

    if (success) {
      setState(() => request.status = 'approved');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Doctor Approved Successfully"),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  // ── Reject handler ──
  Future<void> _handleReject() async {
    setState(() => isProcessing = true);

    final success = await ApiService.rejectDoctor(
      request.requestId!,
    );

    setState(() => isProcessing = false);

    if (success) {
      setState(() => request.status = 'rejected');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Doctor Rejected"),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isPending = request.status.toLowerCase() == 'pending';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Request Details"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── Top profile card ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Avatar
                  GestureDetector(
                    onTap: request.profilePic != null
                        ? () => _showZoomableImage(
                              context,
                              request.profilePic,
                              "Profile Picture",
                            )
                        : null,
                    child: Tooltip(
                      message: "Tap to zoom profile picture",
                      child: CircleAvatar(
                        radius: 44,
                        backgroundColor: AppColors.accent,
                        backgroundImage: request.profilePic != null
                            ? NetworkImage(
                                '${_getServerUrl()}/uploads/${request.profilePic}',
                              )
                            : null,
                        child: request.profilePic == null
                            ? Text(
                                request.doctorName.isNotEmpty
                                    ? request.doctorName[0].toUpperCase()
                                    : "D",
                                style: const TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Name
                  Text(
                    request.doctorName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),

                  // Specialization
                  Text(
                    request.specialization,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor(request.status).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _statusLabel(request.status),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _statusColor(request.status),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // ── Details card ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Personal Information",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow(
                    Icons.email_outlined,
                    "Email",
                    request.email,
                  ),
                  _buildDetailRow(
                    Icons.phone_outlined,
                    "Phone",
                    request.phone,
                  ),
                  _buildDetailRow(
                    Icons.work_history_outlined,
                    "Experience",
                    "${request.experienceYears} years",
                  ),
                  _buildDetailRow(
                    Icons.badge_outlined,
                    "License Number",
                    request.licenseNumber,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // ── Description card ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.description_outlined,
                          size: 20, color: AppColors.primary),
                      SizedBox(width: 8),
                      Text(
                        "Description",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    request.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // ── Documents card ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Documents",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildImageSection(
                    title: "Profile Picture",
                    imagePath: request.profilePic,
                    icon: Icons.person_outlined,
                  ),
                  _buildImageSection(
                    title: "Degree Certificate",
                    imagePath: request.degreePic,
                    icon: Icons.school_outlined,
                  ),
                  _buildImageSection(
                    title: "License Document",
                    imagePath: request.licensePic,
                    icon: Icons.verified_outlined,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Action buttons ──
            if (isPending)
              Row(
                children: [
                  // Approve
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        onPressed: isProcessing ? null : _handleApprove,
                        icon: isProcessing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.check_rounded),
                        label: const Text(
                          "Approve",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 14),

                  // Reject
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        onPressed: isProcessing ? null : _handleReject,
                        icon: isProcessing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.close_rounded),
                        label: const Text(
                          "Reject",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            else
              // Already processed — show status
              Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  color: _statusColor(request.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    "This request has been ${request.status}",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: _statusColor(request.status),
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
