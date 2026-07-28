import 'package:flutter/material.dart';
import 'package:petcare/screens/models/appointment_model.dart';
import 'package:petcare/screens/models/prescription_model.dart';
import 'package:petcare/screens/services/appointment_service.dart';
import 'package:petcare/utils/app_colors.dart';

class ViewPrescriptionPage extends StatefulWidget {
  final Appointment appointment;

  const ViewPrescriptionPage({
    super.key,
    required this.appointment,
  });

  @override
  State<ViewPrescriptionPage> createState() => _ViewPrescriptionPageState();
}

class _ViewPrescriptionPageState extends State<ViewPrescriptionPage> {
  Future<Prescription?>? prescriptionFuture;

  @override
  void initState() {
    super.initState();
    prescriptionFuture = AppointmentService.getPrescription(
      widget.appointment.appointmentId!,
    );
  }

  Widget _buildMetaItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: "Poppins",
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: AppColors.textSecondary.withOpacity(0.75),
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontFamily: "Poppins",
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("View Prescription"),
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
      body: FutureBuilder<Prescription?>(
        future: prescriptionFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.description_outlined, size: 48, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(
                    "No prescription available",
                    style: TextStyle(color: Colors.grey, fontFamily: "Poppins"),
                  ),
                ],
              ),
            );
          }

          final prescription = snapshot.data!;
          final docName = prescription.doctorName.isNotEmpty
              ? prescription.doctorName
              : widget.appointment.doctorName;
          final dateStr = prescription.date.isNotEmpty
              ? prescription.date.split('T')[0]
              : widget.appointment.date;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Card(
              color: Colors.white,
              elevation: 4,
              shadowColor: Colors.black.withOpacity(0.08),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: AppColors.primary.withOpacity(0.15), width: 1.5),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- CLINIC HEADER ---
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.pets_rounded,
                            color: AppColors.primary,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "PetCare+ Clinical Center",
                                style: TextStyle(
                                  fontFamily: "Poppins",
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Digital Veterinary Health Services",
                                style: TextStyle(
                                  fontFamily: "Poppins",
                                  fontSize: 12,
                                  color: AppColors.textSecondary.withOpacity(0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      height: 1.5,
                      color: AppColors.primary.withOpacity(0.15),
                    ),
                    const SizedBox(height: 20),

                    // --- METADATA SECTION ---
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildMetaItem("PATIENT (PET)", widget.appointment.petName),
                              const SizedBox(height: 14),
                              _buildMetaItem("CHIEF COMPLAINT", widget.appointment.issue),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildMetaItem("VETERINARIAN", "Dr. $docName"),
                              const SizedBox(height: 14),
                              _buildMetaItem("DATE ISSUED", dateStr),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Container(
                      height: 1.5,
                      color: AppColors.primary.withOpacity(0.15),
                    ),
                    const SizedBox(height: 24),

                    // --- Rx PRESCRIPTION DETAILS ---
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          "℞",
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary.withOpacity(0.85),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          "Treatment & Instructions",
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Text(
                        prescription.details,
                        style: const TextStyle(
                          fontFamily: "Poppins",
                          fontSize: 14,
                          color: AppColors.textPrimary,
                          height: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // --- FOOTER / DISCLAIMER ---
                    Center(
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              "DIGITALLY VERIFIED PRESCRIPTION",
                              style: TextStyle(
                                fontFamily: "Poppins",
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "This document is a digitally generated medical prescription issued by an authorized veterinarian on the PetCare+ network. No physical signature is required.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: "Poppins",
                              fontSize: 10,
                              color: AppColors.textSecondary.withOpacity(0.85),
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
