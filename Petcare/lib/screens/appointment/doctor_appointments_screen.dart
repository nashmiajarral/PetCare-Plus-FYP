import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:petcare/screens/models/prescription_model.dart';
import 'package:petcare/utils/app_colors.dart';
import 'package:intl/intl.dart';
import 'package:petcare/screens/services/appointment_service.dart';
import 'package:petcare/screens/models/appointment_model.dart';
import 'package:petcare/config/api_config.dart';
import 'package:petcare/screens/chat/chat_screen.dart';
import 'package:petcare/screens/data/current_user.dart';

class DoctorAppointmentsScreen extends StatefulWidget {
  final Appointment appointment;

  const DoctorAppointmentsScreen({super.key, required this.appointment});

  @override
  State<DoctorAppointmentsScreen> createState() =>
      _DoctorAppointmentsScreenState();
}

class _DoctorAppointmentsScreenState
    extends State<DoctorAppointmentsScreen> {
  static const String _serverBase = '${ApiConfig.serverBaseUrl}/uploads/';

  final TextEditingController _prescCtrl = TextEditingController();
  final TextEditingController _medCtrl = TextEditingController();
  final TextEditingController _dosCtrl = TextEditingController();
  final TextEditingController _freqCtrl = TextEditingController();
  final TextEditingController _insCtrl = TextEditingController();
  bool _isSending = false;
  bool _prescriptionSent = false;

  /// Converts a raw image_path value (filename or URL) to a full server URL.
  // String? _resolveImageUrl(String? raw) {
  //   if (raw == null || raw.isEmpty) return null;
  //   if (raw.startsWith('http')) return raw;          // already a full URL
  //   return '$_serverBase$raw';                        // just a filename → prefix
  // }



  //added for the 5 images takay sari show h eik nhi 


List<String> _resolveImageUrls(String? raw) {
  if (raw == null || raw.trim().isEmpty) return [];
  return raw
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .map((e) {
        if (e.startsWith('http')) {
          return e.replaceAll('localhost', ApiConfig.serverIp);
        }
        return '$_serverBase$e';
      })
      .toList();
}
  @override
  void dispose() {
    _prescCtrl.dispose();
    _medCtrl.dispose();
    _dosCtrl.dispose();
    _freqCtrl.dispose();
    _insCtrl.dispose();
    super.dispose();
  }

  Color _urgencyColor(String urgency) {
    switch (urgency.toLowerCase()) {
      case 'high':   return Colors.red;
      case 'medium': return Colors.orange;
      default:       return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appt = widget.appointment;
    final bool hasPrescription =
        _prescriptionSent || appt.prescription != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.black87, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            const Icon(Icons.pets, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            const Text('PET',
                style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 17)),
            const Text('Care',
                style: TextStyle(
                    color: Color(0xFF10B981),
                    fontWeight: FontWeight.bold,
                    fontSize: 17)),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text('Appointment',
                style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Patient overview card ──
            _buildSectionCard(
              title: 'Patient Overview',
              icon: Icons.pets_rounded,
              child: Column(
                children: [
                  // Pet info row
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, Color(0xFF10B981)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: appt.petImageUrl != null && appt.petImageUrl!.isNotEmpty
                              ? Image.network(
                                  appt.petImageUrl!.replaceAll('localhost', ApiConfig.serverIp),
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(Icons.pets, color: Colors.white, size: 28),
                                )
                              : const Icon(Icons.pets, color: Colors.white, size: 28),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              appt.petName.isNotEmpty
                                  ? appt.petName
                                  : 'Unknown Pet',
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Owner: ${appt.doctorName.isNotEmpty ? appt.doctorName : "—"}',
                              style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      // Urgency badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: _urgencyColor(appt.urgency)
                              .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          appt.urgency.isNotEmpty
                              ? appt.urgency.toUpperCase()
                              : 'NORMAL',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _urgencyColor(appt.urgency)),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 16),

                  // Appointment time
                  Row(
                    children: [
                      Expanded(
                          child: _infoBox(
                              Icons.calendar_today_outlined,
                              'Date',
                              appt.date.isNotEmpty ? appt.date : '—')),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _infoBox(
                              Icons.access_time_rounded,
                              'Time',
                              appt.time.isNotEmpty ? appt.time : '—')),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Issue
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade100),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.report_outlined,
                                size: 16, color: Colors.red.shade400),
                            const SizedBox(width: 6),
                            Text(
                              'Reported Issue / Complaint',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.red.shade400),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          appt.issue.isNotEmpty ? appt.issue : '—',
                          style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                              height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Pet image card ──
            // if (appt.imagePath != null) ...[
            //   const SizedBox(height: 16),
            //   _buildSectionCard(
            //     title: 'Pet Photo (Tap to zoom)',
            //     icon: Icons.photo_outlined,
            //     child: GestureDetector(
            //       onTap: () {
            //         final url = _resolveImageUrl(appt.imagePath);
            //         if (url != null) {
            //           Navigator.push(
            //             context,
            //             MaterialPageRoute(
            //               builder: (_) => FullScreenImageViewer(imageUrl: url),
            //             ),
            //           );
            //         }
            //       },
            //       child: ClipRRect(
            //         borderRadius: BorderRadius.circular(12),
            //         child: Stack(
            //           alignment: Alignment.bottomRight,
            //           children: [
            //             _buildPetImage(_resolveImageUrl(appt.imagePath)),
            //             Container(
            //               margin: const EdgeInsets.all(10),
            //               padding: const EdgeInsets.all(6),
            //               decoration: BoxDecoration(
            //                 color: Colors.black.withOpacity(0.6),
            //                 shape: BoxShape.circle,
            //               ),
            //               child: const Icon(Icons.zoom_in_rounded, color: Colors.white, size: 18),
            //             ),
            //           ],
            //         ),
            //       ),
            //     ),
            //   ),
            // ] else ...[
            //   const SizedBox(height: 16),
            //   _buildSectionCard(
            //     title: 'Pet Photo',
            //     icon: Icons.photo_outlined,
            //     child: _noImagePlaceholder(),
            //   ),
            // ],
            // ── Pet image gallery card ──
...() {
  final imageUrls = _resolveImageUrls(appt.imagePath);
  return imageUrls.isEmpty
      ? [
          const SizedBox(height: 16),
          _buildSectionCard(
            title: 'Pet Photo',
            icon: Icons.photo_outlined,
            child: _noImagePlaceholder(),
          ),
        ]
      : [
          const SizedBox(height: 16),
          _buildSectionCard(
            title: imageUrls.length > 1
                ? 'Pet Photos (${imageUrls.length}) — Tap to zoom'
                : 'Pet Photo (Tap to zoom)',
            icon: Icons.photo_outlined,
            child: _buildImageGallery(imageUrls),
          ),
        ];
}(),

            // ── Chat & Video Call (only for accepted appointments) ──
            if (appt.status.toLowerCase() == 'accepted') ...[
              const SizedBox(height: 16),
              _buildSectionCard(
                title: 'Consult with Patient',
                icon: Icons.chat_bubble_outline_rounded,
                child: Column(
                  children: [
                    const Text(
                      'Chat or video call with the patient to examine the pet remotely.',
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(
                                builder: (_) => ChatScreen(
                                  appointmentId:   appt.appointmentId!,
                                  // For doctor-side appointments, appt.doctorName holds
                                  // the CLIENT/patient full name (see Appointment.fromJson)
                                  otherPersonName: appt.doctorName.isNotEmpty ? appt.doctorName : 'Patient',
                                  myRole:          'doctor',
                                  myUserId:        currentUser?.id ?? 0,
                                  otherUserId:     0,
                                ),
                              ));
                            },
                            icon: const Icon(Icons.chat_rounded, size: 18),
                            label: const Text('Open Chat',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            // ── Prescription section ──
            _buildSectionCard(
              title: hasPrescription
                  ? 'Prescription Issued'
                  : 'Write Prescription',
              icon: hasPrescription
                  ? Icons.check_circle_rounded
                  : Icons.medical_services_outlined,
              iconColor: hasPrescription ? Colors.green : AppColors.primary,
              child: hasPrescription
                  ? _buildPrescriptionSentView(appt)
                  : _buildPrescriptionForm(appt),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ── Prescription form ─────────────────────
  Widget _buildPrescriptionForm(Appointment appt) {
    InputDecoration _inputDeco(String label, String hint) {
      return InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
        filled: true,
        fillColor: const Color(0xFFF8FAFB),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fill in the fields below to generate a digital prescription script:',
          style: TextStyle(
              fontSize: 13, color: AppColors.textSecondary, height: 1.4),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _medCtrl,
          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
          decoration: _inputDeco('Medication Name', 'e.g. Amoxicillin, Nexgard'),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _dosCtrl,
                style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                decoration: _inputDeco('Dosage', 'e.g. 250mg, 1 tablet'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _freqCtrl,
                style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                decoration: _inputDeco('Frequency', 'e.g. Twice daily, every 12h'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _insCtrl,
          maxLines: 3,
          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
          decoration: _inputDeco('Special Directions / Notes', 'e.g. Give with food. Keep the pet warm.'),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: _isSending ? null : () => _sendPrescription(appt),
            icon: _isSending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                : const Icon(Icons.send_rounded, size: 18),
            label: Text(
              _isSending ? 'Sending...' : 'Send Prescription',
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }

  // ── Prescription sent view ────────────────
  Widget _buildPrescriptionSentView(Appointment appt) {
    final presc = appt.prescription;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle_rounded,
                  color: Colors.green.shade600, size: 20),
              const SizedBox(width: 8),
              Text(
                'Prescription sent successfully',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade700),
              ),
            ],
          ),
          if (presc?.details != null) ...[
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Text(
              presc!.details ?? '',
              style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                  height: 1.5),
            ),
          ],
          const SizedBox(height: 10),
          if (presc?.date != null)
            Text(
              'Issued on ${presc!.date}',
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textSecondary),
            ),
        ],
      ),
    );
  }

  Future<void> _sendPrescription(Appointment appt) async {
    if (_medCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please enter a medication name'),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }

    final formatted =
        "💊 Medication: ${_medCtrl.text.trim()}\n"
        "⚖️ Dosage: ${_dosCtrl.text.trim().isEmpty ? 'As directed' : _dosCtrl.text.trim()}\n"
        "⏰ Frequency: ${_freqCtrl.text.trim().isEmpty ? 'As directed' : _freqCtrl.text.trim()}\n"
        "📝 Directions: ${_insCtrl.text.trim().isEmpty ? 'None' : _insCtrl.text.trim()}";

    setState(() => _isSending = true);

    final success = await AppointmentService.uploadPrescription(
      appointmentId: appt.appointmentId!,
      notes: formatted,
    );

    setState(() => _isSending = false);

    if (success) {
      appt.prescription = Prescription(
        appointmentId: appt.appointmentId,
        doctorName: appt.doctorName,
        issue: appt.issue,
        details: formatted,
        date: DateFormat.yMMMd().format(DateTime.now()),
        petId: appt.petId,
      );
      appt.status = 'completed';

      setState(() => _prescriptionSent = true);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Prescription sent successfully ✓'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ));
        // Go back after short delay
        await Future.delayed(const Duration(milliseconds: 1200));
        if (mounted) Navigator.pop(context);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Failed to send prescription'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ));
      }
    }
  }

  // ── Helpers ──────────────────────────────
  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
    Color? iconColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: iconColor ?? AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _infoBox(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
Widget _buildImageGallery(List<String> imageUrls) {
  if (imageUrls.length == 1) {
    // Single image — big preview, same as before
    return GestureDetector(
      onTap: () => _openViewer(imageUrls, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          alignment: Alignment.bottomRight,
          children: [
            _buildPetImage(imageUrls[0]),
            _zoomBadge(),
          ],
        ),
      ),
    );
  }

  // Multiple images — horizontal scrollable thumbnail row
  return SizedBox(
    height: 110,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: imageUrls.length,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (_, index) {
        return GestureDetector(
          onTap: () => _openViewer(imageUrls, index),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                Image.network(
                  imageUrls[index],
                  width: 110,
                  height: 110,
                  fit: BoxFit.cover,
                  loadingBuilder: (_, child, progress) =>
                      progress == null ? child : _loadingPlaceholder(size: 110),
                  errorBuilder: (_, __, ___) => _noImagePlaceholder(size: 110),
                ),
                _zoomBadge(),
              ],
            ),
          ),
        );
      },
    ),
  );
}

Widget _zoomBadge() {
  return Container(
    margin: const EdgeInsets.all(6),
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: Colors.black.withOpacity(0.6),
      shape: BoxShape.circle,
    ),
    child: const Icon(Icons.zoom_in_rounded, color: Colors.white, size: 14),
  );
}

void _openViewer(List<String> imageUrls, int initialIndex) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => FullScreenImageViewer(
        imageUrls: imageUrls,
        initialIndex: initialIndex,
      ),
    ),
  );
}
  Widget _buildPetImage(String? url) {
    if (url == null || url.isEmpty) return _noImagePlaceholder();
    return Image.network(
      url,
      height: 200,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (_, child, progress) =>
          progress == null ? child : _loadingPlaceholder(),
      errorBuilder: (_, __, ___) => _noImagePlaceholder(),
    );
  }

  Widget _loadingPlaceholder({double size = 200}) {
  return Container(
    height: size,
    width: size == 200 ? double.infinity : size,
    color: Colors.grey.shade100,
    child: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
  );
}

Widget _noImagePlaceholder({double size = 120}) {
  return Container(
    height: size,
    width: size == 120 ? double.infinity : size,
    decoration: BoxDecoration(
      color: Colors.grey.shade100,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.image_not_supported_outlined, size: 36, color: Colors.grey.shade400),
        const SizedBox(height: 8),
        Text('No image', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
      ],
    ),
  );
}
}

class FullScreenImageViewer extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;

  const FullScreenImageViewer({
    super.key,
    required this.imageUrls,
    this.initialIndex = 0,
  });

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  late final PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: widget.imageUrls.length > 1
            ? Text(
                '${_currentIndex + 1} / ${widget.imageUrls.length}',
                style: const TextStyle(color: Colors.white, fontSize: 14),
              )
            : null,
        centerTitle: true,
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.imageUrls.length,
        onPageChanged: (i) => setState(() => _currentIndex = i),
        itemBuilder: (_, index) => Center(
          child: InteractiveViewer(
            panEnabled: true,
            minScale: 0.5,
            maxScale: 5.0,
            child: Image.network(
              widget.imageUrls[index],
              fit: BoxFit.contain,
              loadingBuilder: (_, child, progress) => progress == null
                  ? child
                  : const Center(child: CircularProgressIndicator(color: Colors.white)),
              errorBuilder: (_, __, ___) => const Center(
                child: Icon(Icons.error_outline, color: Colors.white, size: 48),
              ),
            ),
          ),
        ),
      ),
    );
  }
}