import 'package:petcare/screens/models/user_model.dart';
import 'package:petcare/screens/data/current_user.dart';
import 'package:petcare/screens/services/admin_service.dart';

List<UserModel> fakeUsers = [];

Future<void> fetchUsers() async {

  final users =
  await AdminService.getAllUsers(
    authToken!,
  );

  fakeUsers = users;
}
