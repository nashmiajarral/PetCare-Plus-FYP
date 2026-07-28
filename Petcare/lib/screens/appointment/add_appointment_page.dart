import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:petcare/utils/app_colors.dart';
import 'package:petcare/screens/data/pet_data.dart';
import 'package:petcare/screens/data/appointment_data.dart';
import 'package:petcare/screens/models/appointment_model.dart';
import 'package:petcare/widgets/custom_button.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:petcare/screens/dashboard/client_dashboard.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:petcare/screens/services/appointment_service.dart';
import 'package:petcare/screens/data/doctor_data.dart';
import 'package:petcare/screens/models/doctor_model.dart';

// ── Time slot model ────────────────────────────────────────────
class _TimeSlot {
  final String label;
  final String value;
  const _TimeSlot({required this.label, required this.value});
}

// ── All available daily slots ──────────────────────────────────
const List<_TimeSlot> _allSlots = [
  _TimeSlot(label: '9:00 AM - 10:00 AM',  value: '09:00:00'),
  _TimeSlot(label: '10:00 AM - 11:00 AM', value: '10:00:00'),
  _TimeSlot(label: '11:00 AM - 12:00 PM', value: '11:00:00'),
  _TimeSlot(label: '12:00 PM - 1:00 PM',  value: '12:00:00'),
  _TimeSlot(label: '1:00 PM - 2:00 PM',   value: '13:00:00'),
  _TimeSlot(label: '2:00 PM - 3:00 PM',   value: '14:00:00'),
  _TimeSlot(label: '3:00 PM - 4:00 PM',   value: '15:00:00'),
  _TimeSlot(label: '4:00 PM - 5:00 PM',   value: '16:00:00'),
  _TimeSlot(label: '5:00 PM - 6:00 PM',   value: '17:00:00'),
];

class AddAppointmentPage extends StatefulWidget {
  const AddAppointmentPage({super.key});

  @override
  State<AddAppointmentPage> createState() => _AddAppointmentPageState();
}

class _AddAppointmentPageState extends State<AddAppointmentPage> {
  final _formKey = GlobalKey<FormState>();

  String?       selectedPet;
  int?          selectedDoctor;
  List<dynamic> doctors = [];
  DateTime?     selectedDate;
  _TimeSlot?    selectedSlot;

  final TextEditingController issueController = TextEditingController();
  String urgency = 'Medium';

  final List<XFile>     _selectedImages     = [];
  final List<Uint8List> _selectedImageBytes = [];
  final ImagePicker     _picker             = ImagePicker();

  List<String> _bookedSlotValues = [];
  bool         _loadingSlots     = false;
  bool         isLoading         = false;

  final List<String> petNames = petList
      .where((pet) => pet.status.toLowerCase() == 'approved')
      .map((pet) => pet.name)
      .toList();

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    doctors = await AppointmentService.getDoctors();
    setState(() {});
  }

  List<String> get _selectedDoctorAvailability {
    if (selectedDoctor == null) return [];
    try {
      final doc = doctors.firstWhere((doc) => doc['user_id'] == selectedDoctor);
      final raw = doc['doctorProfile']?['availability'] ?? '';
      if (raw.startsWith('[')) {
        final List decoded = jsonDecode(raw);
        return decoded.map((e) => e.toString()).toList();
      } else if (raw.isNotEmpty) {
        return raw.split(',');
      }
    } catch (_) {}
    return [];
  }

  Future<void> _fetchBookedSlots() async {
    if (selectedDoctor == null || selectedDate == null) return;
    setState(() { _loadingSlots = true; selectedSlot = null; });
    final date   = DateFormat('yyyy-MM-dd').format(selectedDate!);
    final booked = await AppointmentService.getBookedSlots(
      doctorId: selectedDoctor!, date: date,
    );
    setState(() { _bookedSlotValues = booked; _loadingSlots = false; });
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: DateTime.now(),
    );
    if (date != null) {
      setState(() => selectedDate = date);
      await _fetchBookedSlots();
    }
  }

  Future<void> _pickImages(ImageSource source) async {
    if (source == ImageSource.gallery) {
      final picked = await _picker.pickMultiImage();
      for (final img in picked) {
        if (_selectedImages.length >= 5) break;
        final bytes = await img.readAsBytes();
        setState(() { _selectedImages.add(img); _selectedImageBytes.add(bytes); });
      }
    } else {
      if (_selectedImages.length >= 5) { _showMaxImagesSnack(); return; }
      final picked = await _picker.pickImage(source: source);
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() { _selectedImages.add(picked); _selectedImageBytes.add(bytes); });
      }
    }
  }

  void _showMaxImagesSnack() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Maximum 5 images allowed'), backgroundColor: Colors.orange),
    );
  }

  void _removeImage(int index) {
    setState(() { _selectedImages.removeAt(index); _selectedImageBytes.removeAt(index); });
  }

  void _showImageSourceSheet() {
    if (_selectedImages.length >= 5) { _showMaxImagesSnack(); return; }
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined, color: AppColors.primary),
              title: const Text('Take Photo'),
              onTap: () { Navigator.pop(context); _pickImages(ImageSource.camera); },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppColors.primary),
              title: const Text('Choose from Gallery'),
              subtitle: const Text('Select multiple at once'),
              onTap: () { Navigator.pop(context); _pickImages(ImageSource.gallery); },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _bookAppointment() async {
    if (!_formKey.currentState!.validate()) return;
    if (selectedDate == null) { _showError('Please select a date'); return; }
    if (selectedSlot == null) { _showError('Please select a time slot'); return; }

    setState(() => isLoading = true);

    final selectedPetObject = petList.firstWhere((pet) => pet.name == selectedPet);
    final imagesBytes = _selectedImageBytes.map((b) => b.toList()).toList();
    final imageNames  = _selectedImages.map((f) => f.name).toList();

    bool success = await AppointmentService.bookAppointment(
      doctorId:    selectedDoctor!,
      petId:       selectedPetObject.petId!,
      date:        DateFormat('yyyy-MM-dd').format(selectedDate!),
      time:        selectedSlot!.value,
      issue:       issueController.text,
      urgency:     urgency,
      imagesBytes: imagesBytes.isNotEmpty ? imagesBytes : null,
      imageNames:  imageNames.isNotEmpty  ? imageNames  : null,
    );

    setState(() => isLoading = false);

    if (success) {
      appointmentList.add(Appointment(
        petName:    selectedPet!,
        doctorName: doctors.firstWhere((doc) => doc['user_id'] == selectedDoctor)['full_name'],
        date:       DateFormat.yMMMd().format(selectedDate!),
        time:       selectedSlot!.label,
        issue:      issueController.text,
        urgency:    urgency,
        status:     'pending',
        imagePath:  _selectedImages.isNotEmpty ? _selectedImages.first.path : null,
      ));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment booked successfully!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context, true);
    } else {
      _showError('Failed to book appointment. Please try again.');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Book Appointment'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: AppColors.primary),
        titleTextStyle: const TextStyle(
          color: AppColors.textPrimary, fontSize: 18,
          fontWeight: FontWeight.bold, fontFamily: 'Poppins',
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, spreadRadius: 2),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // PET
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                          labelText: 'Select Pet', prefixIcon: Icon(Icons.pets)),
                      items: petNames.map((pet) =>
                          DropdownMenuItem(value: pet, child: Text(pet))).toList(),
                      onChanged: (v) => setState(() => selectedPet = v),
                      validator: (v) => v == null ? 'Select a pet' : null,
                    ),
                    const SizedBox(height: 16),

                    // DOCTOR
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                          labelText: 'Select Doctor', prefixIcon: Icon(Icons.person_outline)),
                      items: doctors.map((doc) => DropdownMenuItem<String>(
                        value: doc['user_id'].toString(),
                        child: Text(doc['full_name']),
                      )).toList(),
                      onChanged: (v) async {
                        setState(() => selectedDoctor = int.parse(v!));
                        await _fetchBookedSlots();
                      },
                      validator: (v) => v == null ? 'Select a doctor' : null,
                    ),
                    const SizedBox(height: 16),

                    // ISSUE
                    TextFormField(
                      controller: issueController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Pet Issue / Symptoms',
                        prefixIcon: Icon(Icons.medical_information),
                        hintText: 'e.g. vomiting, fever, not eating',
                      ),
                      validator: (v) => v!.isEmpty ? 'Describe the issue' : null,
                    ),
                    const SizedBox(height: 16),

                    // URGENCY
                    DropdownButtonFormField<String>(
                      value: urgency,
                      decoration: const InputDecoration(
                          labelText: 'Urgency', prefixIcon: Icon(Icons.warning_amber_outlined)),
                      items: ['Low', 'Medium', 'High'].map((l) =>
                          DropdownMenuItem(value: l, child: Text(l))).toList(),
                      onChanged: (v) => setState(() => urgency = v!),
                    ),
                    const SizedBox(height: 16),

                    // MULTIPLE IMAGES
                    _buildImageSection(),
                    const SizedBox(height: 16),

                    // DATE PICKER
                    _buildDateTile(),
                    const SizedBox(height: 16),

                    // TIME SLOTS
                    _buildSlotSection(),
                    const SizedBox(height: 28),

                    // BOOK BUTTON
                    PrimaryButton(
                      text: 'Book Appointment',
                      isLoading: isLoading,
                      onPressed: _bookAppointment,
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

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.photo_library_outlined, size: 18, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              'Pet Photos  (${_selectedImages.length}/5)',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 110,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              ..._selectedImageBytes.asMap().entries.map((entry) {
                final i = entry.key; final bytes = entry.value;
                return Stack(
                  children: [
                    Container(
                      width: 100, height: 100,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        image: DecorationImage(image: MemoryImage(bytes), fit: BoxFit.cover),
                      ),
                    ),
                    Positioned(
                      top: 4, right: 14,
                      child: GestureDetector(
                        onTap: () => _removeImage(i),
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                          child: const Icon(Icons.close, size: 14, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                );
              }),
              if (_selectedImages.length < 5)
                GestureDetector(
                  onTap: _showImageSourceSheet,
                  child: Container(
                    width: 100, height: 100,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primary.withOpacity(0.4), width: 1.5),
                      borderRadius: BorderRadius.circular(12),
                      color: AppColors.primary.withOpacity(0.05),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_photo_alternate_outlined, size: 28,
                            color: AppColors.primary.withOpacity(0.7)),
                        const SizedBox(height: 4),
                        Text(
                          _selectedImages.isEmpty ? 'Add Photo' : 'Add More',
                          style: TextStyle(fontSize: 12, color: AppColors.primary.withOpacity(0.8)),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateTile() {
    return InkWell(
      onTap: _pickDate,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(
              color: selectedDate != null ? AppColors.primary : Colors.grey.shade400),
          borderRadius: BorderRadius.circular(12),
          color: selectedDate != null ? AppColors.primary.withOpacity(0.05) : Colors.transparent,
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_outlined,
                color: selectedDate != null ? AppColors.primary : Colors.grey),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                selectedDate == null
                    ? 'Select Appointment Date'
                    : DateFormat('EEEE, MMM d, y').format(selectedDate!),
                style: TextStyle(fontSize: 15,
                    color: selectedDate != null ? AppColors.textPrimary : Colors.grey),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildSlotSection() {
    final bool slotReady = selectedDoctor != null && selectedDate != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.access_time_rounded, size: 18, color: AppColors.primary),
            const SizedBox(width: 6),
            const Text('Available Time Slots',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary)),
            if (_loadingSlots) ...[
              const SizedBox(width: 10),
              const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
            ],
          ],
        ),
        const SizedBox(height: 10),

        if (!slotReady)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: const Column(
              children: [
                Icon(Icons.info_outline, color: Colors.grey, size: 22),
                SizedBox(height: 6),
                Text('Select a doctor and date first',
                    style: TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
          )
        else Builder(
          builder: (context) {
            final doctorAvailability = _selectedDoctorAvailability;
            final displaySlots = doctorAvailability.isEmpty
                ? _allSlots
                : _allSlots.where((s) => doctorAvailability.contains(s.value)).toList();

            if (displaySlots.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    "No available slots for this doctor today.",
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ),
              );
            }

            return Wrap(
              spacing: 10, runSpacing: 10,
              children: displaySlots.map((slot) {
              final isBooked   = _bookedSlotValues.contains(slot.value);
              final isSelected = selectedSlot?.value == slot.value;

              // Check if this slot is in the past (today only)
              final serverTimeStr = AppointmentService.serverTime;
              final now = serverTimeStr != null
                  ? DateTime.parse(serverTimeStr).toLocal()
                  : DateTime.now();
              final isToday = selectedDate != null &&
                  selectedDate!.year  == now.year &&
                  selectedDate!.month == now.month &&
                  selectedDate!.day   == now.day;
              final slotHour = int.parse(slot.value.split(':')[0]);
              final isPast   = isToday && slotHour <= now.hour;

              final bool isDisabled = isBooked || isPast;

              Color  bgColor, textColor, borderColor;
              Widget? icon;

              if (isPast && !isBooked) {
                // Past slot style
                bgColor     = Colors.orange.shade50;
                textColor   = Colors.orange.shade300;
                borderColor = Colors.orange.shade200;
                icon        = Icon(Icons.history, size: 13, color: Colors.orange.shade300);
              } else if (isBooked) {
                bgColor = Colors.grey.shade100; textColor = Colors.grey.shade400;
                borderColor = Colors.grey.shade300;
                icon = const Icon(Icons.lock_outline, size: 13, color: Colors.grey);
              } else if (isSelected) {
                bgColor = AppColors.primary; textColor = Colors.white;
                borderColor = AppColors.primary; icon = null;
              } else {
                bgColor = Colors.white; textColor = AppColors.textPrimary;
                borderColor = AppColors.primary.withOpacity(0.4); icon = null;
              }

              return GestureDetector(
                onTap: isDisabled ? null : () => setState(() => selectedSlot = slot),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: borderColor, width: 1.4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(slot.label, style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: textColor,
                        decoration: isDisabled ? TextDecoration.lineThrough : null,
                        decorationColor: isPast
                            ? Colors.orange.shade300
                            : Colors.grey.shade400,
                      )),
                      if (icon != null) ...[const SizedBox(width: 4), icon],
                    ],
                  ),
                ),
              );
            }).toList(),
          );
          }),

        if (slotReady && !_loadingSlots) ...[
          const SizedBox(height: 12),
          Wrap(spacing: 16, runSpacing: 8, children: [
            _legendDot(AppColors.primary.withOpacity(0.35), 'Available'),
            _legendDot(Colors.grey.shade300, 'Booked'),
            _legendDot(Colors.orange.shade200, 'Past'),
            if (selectedSlot != null) _legendDot(AppColors.primary, 'Selected'),
          ]),
        ],
      ],
    );
  }

  Widget _legendDot(Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 10, height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
    ],
  );
}

