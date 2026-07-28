import 'package:flutter/material.dart';
import 'package:petcare/screens/data/appointment_data.dart';
import 'package:petcare/screens/data/user_data.dart';
import 'package:petcare/screens/data/current_user.dart';
import 'package:petcare/screens/models/user_model.dart';
import 'package:petcare/screens/data/pet_data.dart';
import 'package:petcare/screens/admin/appointments_screen.dart';
import 'package:petcare/screens/admin/doctors_screen.dart';
import 'package:petcare/screens/admin/users_screen.dart';
import 'package:petcare/screens/splash/splash_screen.dart';
import 'package:petcare/screens/admin/product_manage/product_manage_screen.dart';
import 'package:petcare/screens/admin/order_manage.dart';
import 'package:petcare/screens/admin/doctor_req_page.dart';
import 'package:petcare/screens/services/admin_service.dart';
import 'package:petcare/screens/admin/pet_approval_page.dart';
import 'package:petcare/widgets/ai_chat_widget.dart';
import 'package:petcare/utils/app_colors.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int totalAppointments = 0;
  int totalDoctors = 0;
  int totalUsers = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() => isLoading = true);
    try {
      final data = await AdminService.getDashboardStats(authToken!);
      if (data != null && mounted) {
        setState(() {
          totalUsers = data['totalUsers'] ?? 0;
          totalDoctors = data['totalDoctors'] ?? 0;
          totalAppointments = data['totalAppointments'] ?? 0;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 700;

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: const AIChatFAB(isAdmin: true),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 1,
        titleSpacing: 16,
        title: Row(
          children: [
            const Icon(Icons.pets, color: AppColors.primary, size: 24),
            const SizedBox(width: 8),
            const Text(
              "PET",
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Text(
              "Care",
              style: TextStyle(
                color: Color(0xFF10B981),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                "ADMIN",
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app_rounded, color: AppColors.primary),
            tooltip: "Logout",
            onPressed: () {
              currentUser = null;
              currentDoctorDetails = null;
              authToken = null;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const SplashScreen()),
                (route) => false,
              );
            },
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Greeting Header Banner ──
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color.fromARGB(255, 45, 56, 55), Color.fromARGB(255, 48, 59, 56)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color.fromARGB(255, 33, 37, 26).withOpacity(0.25),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            "Control Panel",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            "Welcome back ",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            "Manage clinic schedules, doctor requests, users, and the store catalog",
                            style: TextStyle(
                              color: Color.fromRGBO(255, 255, 255, 0.9),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ── STATS SECTION ──
                    const Text(
                      "Statistics Overview",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 14),
                    isMobile
                        ? Column(
                            children: [
                              _buildStatCard("Total Appointments", totalAppointments, Icons.calendar_today_rounded, AppColors.primary),
                              const SizedBox(height: 12),
                              _buildStatCard("Active Doctors", totalDoctors, Icons.medical_services_rounded, const Color(0xFF10B981)),
                              const SizedBox(height: 12),
                              _buildStatCard("Registered Clients", totalUsers, Icons.people_alt_rounded, Colors.teal),
                            ],
                          )
                        : Row(
                            children: [
                              _buildStatCard("Total Appointments", totalAppointments, Icons.calendar_today_rounded, AppColors.primary),
                              const SizedBox(width: 16),
                              _buildStatCard("Active Doctors", totalDoctors, Icons.medical_services_rounded, const Color(0xFF10B981)),
                              const SizedBox(width: 16),
                              _buildStatCard("Registered Clients", totalUsers, Icons.people_alt_rounded, Colors.teal),
                            ],
                          ),

                    const SizedBox(height: 32),

                    // ── BUTTONS GRID ──
                    const Text(
                      "Quick Management Actions",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 14),

                    GridView.count(
                      crossAxisCount: isMobile ? 1 : 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: isMobile ? 4.2 : 3.2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildMenuBox(
                          title: "Manage Appointments",
                          subtitle: "Approve, update, or cancel schedules",
                          icon: Icons.calendar_month_rounded,
                          color: AppColors.primary,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const AppointmentsScreen()),
                            );
                            loadData();
                          },
                        ),
                        _buildMenuBox(
                          title: "Doctor Requests",
                          subtitle: "Review applications for vet accounts",
                          icon: Icons.assignment_ind_rounded,
                          color: const Color(0xFF10B981),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const DoctorRequestsManagePage()),
                            );
                            loadData();
                          },
                        ),
                        _buildMenuBox(
                          title: "Manage Doctors",
                          subtitle: "View and delete registered veterinarians",
                          icon: Icons.health_and_safety_rounded,
                          color: Colors.teal,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const DoctorsScreen()),
                            );
                            loadData();
                          },
                        ),
                        _buildMenuBox(
                          title: "Manage Users",
                          subtitle: "View and delete registered pet owners",
                          icon: Icons.people_alt_rounded,
                          color: Colors.teal.shade700,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const UsersScreen()),
                            );
                            loadData();
                          },
                        ),
                        _buildMenuBox(
                          title: "Manage Products",
                          subtitle: "Update items, pricing, and details",
                          icon: Icons.shopping_bag_rounded,
                          color: const Color(0xFFF59E0B),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const ManageProductsScreen()),
                            );
                            loadData();
                          },
                        ),
                        _buildMenuBox(
                          title: "Manage Orders",
                          subtitle: "Check marketplace purchases",
                          icon: Icons.receipt_long_rounded,
                          color: const Color(0xFFEF4444),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const OrdersScreen()),
                            );
                            loadData();
                          },
                        ),
                        _buildMenuBox(
                          title: "Pet Approvals",
                          subtitle: "Review new client pet submissions",
                          icon: Icons.pets_rounded,
                          color: Colors.purple,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const PetApprovalPage()),
                            );
                            loadData();
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard(String title, int value, IconData icon, Color color) {
    return Expanded(
      flex: MediaQuery.of(context).size.width < 700 ? 0 : 1,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "$value",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuBox({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade100),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
