import '../models/appointment_model.dart';

import 'current_user.dart';

import 'package:petcare/screens/services/admin_service.dart';

List<Appointment>
appointmentList = [];

Future<void>
fetchAppointments() async {

  final appointments =
  await AdminService
      .getAllAppointments(
    authToken!,
  );

  appointmentList =
      appointments;
}

