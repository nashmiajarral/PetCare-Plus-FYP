import 'package:flutter/material.dart';
import 'package:petcare/utils/app_colors.dart';
import 'package:petcare/screens/data/user_data.dart';
import 'package:petcare/screens/data/current_user.dart';
import 'package:petcare/screens/models/user_model.dart';
import 'package:petcare/widgets/custom_textfield.dart';
import 'package:petcare/widgets/custom_button.dart';
import 'login_page.dart';
import 'package:petcare/screens/dashboard/client_dashboard.dart';
import 'package:petcare/screens/appointment/doctor_appointments_screen.dart';
import 'package:petcare/screens/doctor/DoctorApplication.dart';
import 'package:petcare/screens/services/api_services.dart';



class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String? selectedRole;
  bool obscurePassword = true;
  bool isLoading = false;

  final List<String> roles = ["Client", "Doctor"];


  void signupUser() async {

    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {

      final result = await ApiService.registerUser(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
        phone: phoneController.text.trim(),
        role: selectedRole ?? "Client",
      );

      setState(() => isLoading = false);

      if (result['userId'] == null) {

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: Colors.red,
          ),
        );

        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: Colors.green,
        ),
      );

// 🔥 ROLE BASED NAVIGATION
      switch ((selectedRole ?? "client").toLowerCase()) {

        case "doctor":

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => DoctorApplicationPage(
                doctor: UserModel(
                  id: result['userId'],
                  name: nameController.text.trim(),
                  email: emailController.text.trim(),
                  phone: phoneController.text.trim(),
                  role: "Doctor",
                  password: passwordController.text.trim(),
                ),
              ),
            ),
          );

          break;



        default:
          setState(() => isLoading = true);
          try {
            await ApiService.loginUser(
              emailController.text.trim(),
              passwordController.text.trim(),
            );
          } catch (e) {
            print("Auto-login error: $e");
          }
          setState(() => isLoading = false);

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const ClientDashboard(),
            ),
          );
      }

    } catch (e) {

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Create Account"),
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
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Join PetCare",
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 20),

                    // NAME
                    CustomTextField(
                      controller: nameController,
                      label: "Full Name",
                      icon: Icons.person_outline,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Enter your full name";
                        }
                        final nameRegex = RegExp(r"^[a-zA-Z\s]+$");
                        if (!nameRegex.hasMatch(value.trim())) {
                          return "Full name must contain only letters";
                        }
                        if (value.trim().length < 2) {
                          return "Full name must be at least 2 characters";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // EMAIL
                    CustomTextField(
                      controller: emailController,
                      label: "Email",
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Enter your email address";
                        }
                        final emailRegex = RegExp(
                          r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
                        );
                        if (!emailRegex.hasMatch(value.trim())) {
                          return "Enter a valid email (e.g. user@example.com)";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // PHONE
                    CustomTextField(
                      controller: phoneController,
                      label: "Phone Number",
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Enter your phone number";
                        }
                        final phoneRegex = RegExp(r'^[0-9]{11}$');
                        if (!phoneRegex.hasMatch(value.trim())) {
                          return "Phone number must be exactly 11 digits";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // ROLE DROPDOWN
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: "Select Role",
                        prefixIcon: Icon(Icons.account_circle_outlined),
                      ),
                      value: selectedRole,
                      items: roles
                          .map(
                            (role) => DropdownMenuItem(
                          value: role,
                          child: Text(role),
                        ),
                      )
                          .toList(),
                      onChanged: (value) {
                        setState(() => selectedRole = value);
                      },
                      validator: (value) =>
                      value == null ? "Select your role" : null,
                    ),
                    const SizedBox(height: 16),

                    // PASSWORD
                    CustomTextField(
                      controller: passwordController,
                      label: "Password",
                      icon: Icons.lock_outline,
                      obscureText: obscurePassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                      ),
                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return "Password must be at least 6 characters";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 25),

                    // SIGNUP BUTTON
                PrimaryButton(
                  text: "Create Account",
                  textColor:AppColors.textLight,
                  isLoading: isLoading,
                  onPressed: signupUser,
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
}
