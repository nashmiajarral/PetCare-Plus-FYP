import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:petcare/screens/models/pet_model.dart';
import 'package:petcare/screens/models/prescription_model.dart';
import 'package:petcare/screens/models/pet_medical_record_model.dart';
import 'package:petcare/screens/services/appointment_service.dart';
import 'package:petcare/screens/services/pet_service.dart';
import 'package:petcare/utils/app_colors.dart';

class PetMedicalHistoryPage extends StatefulWidget {
  final Pet pet;

  const PetMedicalHistoryPage({
    super.key,
    required this.pet,
  });

  @override
  State<PetMedicalHistoryPage> createState() => _PetMedicalHistoryPageState();
}

class _PetMedicalHistoryPageState extends State<PetMedicalHistoryPage> with SingleTickerProviderStateMixin {
  List<Prescription> _telemedHistory = [];
  List<PetMedicalRecordModel> _customLogs = [];
  bool _isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() => _isLoading = true);
    final telemedData = await AppointmentService.getPetMedicalHistory(widget.pet.petId!);
    final customData = await PetService.getMedicalRecords(widget.pet.petId!);
    setState(() {
      _telemedHistory = telemedData;
      _customLogs = customData;
      _isLoading = false;
    });
  }

  String _formatDate(String dateStr) {
    try {
      final parsed = DateTime.parse(dateStr);
      return DateFormat.yMMMd().format(parsed.toLocal());
    } catch (_) {
      return dateStr;
    }
  }

  void _showAddLogBottomSheet() {
    final formKey = GlobalKey<FormState>();
    final diagCtrl = TextEditingController();
    final treatCtrl = TextEditingController();
    final vaccineCtrl = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 24,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Add Health & Vaccine Log",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Date Selector
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now().add(const Duration(days: 30)),
                          );
                          if (picked != null) {
                            setModalState(() => selectedDate = picked);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade200),
                            borderRadius: BorderRadius.circular(12),
                            color: const Color(0xFFF8F9FC),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Date: ${DateFormat.yMMMd().format(selectedDate)}",
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                              ),
                              const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.primary),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Vaccine details
                      TextFormField(
                        controller: vaccineCtrl,
                        decoration: InputDecoration(
                          labelText: "Vaccination Administered (Optional)",
                          hintText: "e.g. DHPP Booster, Rabies Vaccine",
                          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Diagnosis details
                      TextFormField(
                        controller: diagCtrl,
                        decoration: InputDecoration(
                          labelText: "Notes / Diagnosis",
                          hintText: "e.g. Routine Checkup, Deworming",
                          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty ? "Notes is required" : null,
                      ),
                      const SizedBox(height: 16),
                      // Treatment details
                      TextFormField(
                        controller: treatCtrl,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: "Treatment Plan / Medication (Optional)",
                          hintText: "e.g. Applied Nexgard ticks prevention",
                          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (formKey.currentState!.validate()) {
                              final success = await PetService.addMedicalRecord(
                                petId: widget.pet.petId!,
                                diagnosis: diagCtrl.text.trim(),
                                treatment: treatCtrl.text.trim(),
                                vaccinationDetails: vaccineCtrl.text.trim(),
                                recordDate: DateFormat('yyyy-MM-dd').format(selectedDate),
                              );
                              if (success) {
                                Navigator.pop(ctx);
                                _loadAll();
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Log added successfully"),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text(
                            "Save Record",
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCustomLogsTab() {
    if (_customLogs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_edu_rounded, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text(
              "No custom health logs entered yet.",
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Tap the '+' button to log custom checkups or vaccines.",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _customLogs.length,
      itemBuilder: (context, index) {
        final log = _customLogs[index];
        final hasVaccine = log.vaccinationDetails.isNotEmpty;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade100),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.01),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: hasVaccine ? Colors.teal.shade50 : Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        hasVaccine ? "VACCINE ADMINISTERED" : "HEALTH LOG",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: hasVaccine ? Colors.teal.shade700 : Colors.blue.shade700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    Text(
                      _formatDate(log.recordDate),
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                    ),
                  ],
                ),
                if (hasVaccine) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.vaccines_rounded, color: Colors.teal, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          log.vaccinationDetails,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                const Text(
                  "Diagnosis / Notes:",
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  log.diagnosis,
                  style: const TextStyle(fontSize: 14, color: AppColors.textPrimary, height: 1.4),
                ),
                if (log.treatment.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    "Treatment / Medication Plan:",
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    log.treatment,
                    style: const TextStyle(fontSize: 14, color: AppColors.textPrimary, height: 1.4),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTelemedHistoryTab() {
    if (_telemedHistory.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.video_chat_rounded, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text(
              "No clinical prescriptions found.",
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Vaccines and notes from your appointments will appear here.",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _telemedHistory.length,
      itemBuilder: (context, index) {
        final prescription = _telemedHistory[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade100),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.01),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified_user_rounded, color: AppColors.primary, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        "CLINICAL NOTE",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade500,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    _formatDate(prescription.date),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                "Issued by: Dr. ${prescription.doctorName}",
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                "Complaint: ${prescription.issue}",
                style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: Color(0xFFF3F4F6)),
              ),
              const Text(
                "Prescription Directions:",
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey),
              ),
              const SizedBox(height: 4),
              Text(
                prescription.details,
                style: const TextStyle(fontSize: 14, color: AppColors.textPrimary, height: 1.4),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        title: Text(
          "${widget.pet.name}'s Medical Profile",
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.primary),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          tabs: const [
            Tab(text: "Vaccines & Logs"),
            Tab(text: "Clinical Notes"),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildCustomLogsTab(),
                _buildTelemedHistoryTab(),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddLogBottomSheet,
        backgroundColor: AppColors.primary,
        elevation: 4,
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
    );
  }
}
