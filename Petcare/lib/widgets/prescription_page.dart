import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:petcare/utils/app_colors.dart';
import 'package:petcare/utils/user_data.dart';

class PrescriptionPage extends StatefulWidget {
  final int index;

  const PrescriptionPage({super.key, required this.index});

  @override
  State<PrescriptionPage> createState() => _PrescriptionPageState();
}

class _PrescriptionPageState extends State<PrescriptionPage> {

  final TextEditingController controller = TextEditingController();

  void savePrescription() {
    if (controller.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please write prescription"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // ✅ FIX: Assign object instead of string
    appointmentList[widget.index].prescription = Prescription(
      details: controller.text,
      date: DateFormat.yMMMd().format(DateTime.now()),
    );

    // ✅ IMPORTANT: Update status
    appointmentList[widget.index].status = "Completed";

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Prescription added successfully"),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    final appointment = appointmentList[widget.index];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Add Prescription")),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // 🔹 Appointment Info (PRO TOUCH)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Pet: ${appointment.petName}"),
                  Text("Issue: ${appointment.issue}"),
                  Text("Urgency: ${appointment.urgency}"),
                ],
              ),
            ),

            // 🔹 Prescription Input
            TextField(
              controller: controller,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: "Prescription Details",
                hintText: "e.g. Give medicine twice daily...",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            // 🔹 Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: savePrescription,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text("Save Prescription"),
              ),
            )
          ],
        ),
      ),
    );
  }
}
