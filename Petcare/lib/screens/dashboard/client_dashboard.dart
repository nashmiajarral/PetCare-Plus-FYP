import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:petcare/utils/app_colors.dart';
import 'package:petcare/screens/data/user_data.dart';
import 'package:petcare/screens/data/pet_data.dart';
import 'package:petcare/screens/data/current_user.dart';
import 'package:petcare/screens/data/order_data.dart';
import 'package:petcare/screens/pet/add_pet_page.dart';
import 'package:petcare/screens/appointment/add_appointment_page.dart';
import 'package:petcare/screens/pet/pet_profile_page.dart';
import 'package:petcare/screens/splash/splash_screen.dart';
import 'package:petcare/screens/prescription/view_prescription_page.dart';
import 'package:petcare/screens/prescription/prescription_history_page.dart';
import 'package:petcare/screens/marketplace/marketplace_screen.dart';
import 'package:petcare/screens/marketplace/client_orders.dart';
import 'package:petcare/screens/services/pet_service.dart';
import 'package:petcare/screens/services/appointment_service.dart';
import 'package:petcare/screens/services/marketplace_service.dart';
import 'package:petcare/screens/models/appointment_model.dart';
import 'package:petcare/widgets/ai_chat_widget.dart';
import 'package:petcare/config/api_config.dart';
import 'package:petcare/screens/chat/chat_screen.dart';


class ClientDashboard extends StatefulWidget {
  const ClientDashboard({super.key});

  @override
  State createState() => _ClientDashboardState();
}

class _ClientDashboardState extends State<ClientDashboard> {
  List<Appointment> appointments = [];
  List<dynamic> doctors = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _isLoading = true);
    await Future.wait([
      loadPets(),
      loadAppointments(),
      loadDoctors(),
    ]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadOrders();
    });
    setState(() => _isLoading = false);
  }

  Future<void> loadPets() async {
    petList = await PetService.getMyPets();
    if (mounted) setState(() {});
  }

  Future<void> loadAppointments() async {
    final data = await AppointmentService.getClientAppointments();
    if (mounted) setState(() => appointments = List.from(data));
  }

  Future<void> loadDoctors() async {
    final data = await AppointmentService.getDoctors();
    if (mounted) setState(() => doctors = data);
  }

  Future<void> loadOrders() async {
    final fetchedOrders = await MarketplaceService.getMyOrders();
    if (mounted) {
      setState(() {
        orders.clear();
        orders.addAll(fetchedOrders);
      });
    }
  }

  // ── Status helpers ──
  Color _statusColor(String s) {
    switch (s.toLowerCase()) {
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'accepted':
        return AppColors.primary;
      case 'completed':
        return AppColors.success;
      case 'rejected':
        return AppColors.error;
      default:
        return Colors.grey;
    }
  }

  IconData _statusIcon(String s) {
    switch (s.toLowerCase()) {
      case 'pending':
        return Icons.hourglass_top_rounded;
      case 'accepted':
        return Icons.check_circle_outline_rounded;
      case 'completed':
        return Icons.task_alt_rounded;
      case 'rejected':
        return Icons.cancel_outlined;
      default:
        return Icons.help_outline;
    }
  }

  // ── Doctor detail bottom sheet ──
  void _showDoctorDetail(dynamic doc) {
    final profile = doc['doctorProfile'];
    final name = doc['full_name'] ?? 'Doctor';
    final email = doc['email'] ?? '';
    final phone = doc['phone'] ?? '';
    final specialization = profile?['specialization'] ?? 'General';
    final experience = profile?['experience_years'] ?? 0;
    final availability = profile?['availability'] ?? 'N/A';
    final profilePic = profile?['profile_pic'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.65,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 20),

            // ── Profile Header ──
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.primary, Color(0xFF10B981)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(3),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                backgroundImage: profilePic != null
                    ? NetworkImage(
                        '${ApiConfig.serverBaseUrl}/uploads/$profilePic')
                    : null,
                child: profilePic == null
                    ? Text(
                        name.isNotEmpty ? name[0].toUpperCase() : 'D',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Dr. $name',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              specialization,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),

            // Availability badge
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    availability,
                    style: const TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Info Row ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Row(
                children: [
                  _DoctorInfoTile(
                    icon: Icons.work_history_outlined,
                    label: 'Experience',
                    value: '$experience yrs',
                  ),
                  Container(
                      width: 1, height: 40, color: Colors.grey.shade200),
                  _DoctorInfoTile(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: email.isNotEmpty ? email : 'N/A',
                  ),
                  Container(
                      width: 1, height: 40, color: Colors.grey.shade200),
                  _DoctorInfoTile(
                    icon: Icons.phone_outlined,
                    label: 'Phone',
                    value: phone.isNotEmpty ? phone : 'N/A',
                  ),
                ],
              ),
            ),

            const Spacer(),

            // ── Book Appointment Button ──
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 30),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddAppointmentPage(),
                      ),
                    ).then((_) => loadAppointments());
                  },
                  icon: const Icon(Icons.calendar_month_rounded, size: 20),
                  label: const Text(
                    'Book Appointment',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userName = currentUser?.name ?? 'there';
    final today = DateFormat('EEEE, MMM d').format(DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      floatingActionButton: const AIChatFAB(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      // ── App Bar ──
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leadingWidth: 150,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.pets,
                      color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 8),
                const Text(
                  "PetCare+",
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
        title: const SizedBox.shrink(),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.storefront_outlined,
                  color: AppColors.textPrimary, size: 20),
            ),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const MarketplaceScreen()),
              );
              setState(() {});
            },
          ),
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child:
                  const Icon(Icons.exit_to_app, color: Colors.red, size: 20),
            ),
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
          const SizedBox(width: 8),
        ],
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _loadAll,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ═══════════════════════════════════════════
                    // GREETING HEADER
                    // ═══════════════════════════════════════════
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, Color(0xFF10B981)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            today,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Hello, $userName!',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Your pets deserve the best care',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ═══════════════════════════════════════════
                    // QUICK ACTIONS
                    // ═══════════════════════════════════════════
                    SizedBox(
                      height: 90,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _QuickAction(
                            icon: Icons.pets,
                            label: 'Add Pet',
                            color: AppColors.primary,
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const AddPetPage()),
                              );
                              if (result == true) loadPets();
                            },
                          ),
                          _QuickAction(
                            icon: Icons.calendar_month_rounded,
                            label: 'Book Appt',
                            color: const Color(0xFF7C3AED),
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const AddAppointmentPage()),
                              );
                              if (result == true) loadAppointments();
                            },
                          ),
                          _QuickAction(
                            icon: Icons.storefront_rounded,
                            label: 'Shop',
                            color: const Color(0xFFEC4899),
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const MarketplaceScreen()),
                              );
                              setState(() {});
                            },
                          ),
                          _QuickAction(
                            icon: Icons.receipt_long_rounded,
                            label: 'My Orders',
                            color: const Color(0xFFF59E0B),
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const MyOrdersScreen()),
                              );
                              await loadOrders();
                            },
                          ),
                          _QuickAction(
                            icon: Icons.description_outlined,
                            label: 'Prescriptions',
                            color: const Color(0xFF10B981),
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const PrescriptionHistoryPage()),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ═══════════════════════════════════════════
                    // MY PETS
                    // ═══════════════════════════════════════════
                    _SectionHeader(
                      title: 'My Pets',
                      trailing:
                          '${petList.length} ${petList.length == 1 ? 'pet' : 'pets'}',
                    ),
                    const SizedBox(height: 12),

                    SizedBox(
                      height: 120,
                      child: petList.isEmpty
                          ? Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24, vertical: 16),
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color: Colors.grey.shade200),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.pets,
                                        color: Colors.grey.shade400,
                                        size: 28),
                                    const SizedBox(width: 12),
                                    Text(
                                      'No pets added yet',
                                      style: TextStyle(
                                        color: Colors.grey.shade500,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: petList.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 14),
                              itemBuilder: (_, index) {
                                final pet = petList[index];
                                return GestureDetector(
                                  onTap: () async {
                                    final result =
                                        await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => PetProfilePage(
                                          pet: pet,
                                          index: index,
                                        ),
                                      ),
                                    );
                                    if (result == true) loadPets();
                                    setState(() {});
                                  },
                                  child: Container(
                                    width: 230,
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius:
                                          BorderRadius.circular(18),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withOpacity(0.06),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        // Pet avatar
                                        Container(
                                          width: 56,
                                          height: 56,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            color: AppColors.accent,
                                            image: pet.imageUrl != null
                                                ? DecorationImage(
                                                    image: NetworkImage(
                                                        pet.imageUrl!),
                                                    fit: BoxFit.cover,
                                                  )
                                                : null,
                                          ),
                                          child: pet.imageUrl == null
                                              ? const Icon(Icons.pets,
                                                  color:
                                                      AppColors.primary,
                                                  size: 24)
                                              : null,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                pet.name,
                                                style: const TextStyle(
                                                  fontWeight:
                                                      FontWeight.bold,
                                                  fontSize: 16,
                                                  color: AppColors
                                                      .textPrimary,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow
                                                    .ellipsis,
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${pet.type} • ${pet.breed}',
                                                style: const TextStyle(
                                                  color: AppColors
                                                      .textSecondary,
                                                  fontSize: 12,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow
                                                    .ellipsis,
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 8,
                                                        vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: AppColors.primary
                                                          .withOpacity(0.08),
                                                      borderRadius:
                                                          BorderRadius
                                                              .circular(8),
                                                    ),
                                                    child: Text(
                                                      '${pet.age} yrs',
                                                      style: const TextStyle(
                                                        color:
                                                            AppColors.primary,
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 8,
                                                        vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: pet.status.toLowerCase() == 'approved'
                                                          ? AppColors.success.withOpacity(0.08)
                                                          : (pet.status.toLowerCase() == 'rejected'
                                                              ? AppColors.error.withOpacity(0.08)
                                                              : Colors.orange.withOpacity(0.08)),
                                                      borderRadius:
                                                          BorderRadius
                                                              .circular(8),
                                                    ),
                                                    child: Text(
                                                      pet.status.toUpperCase(),
                                                      style: TextStyle(
                                                        color: pet.status.toLowerCase() == 'approved'
                                                            ? AppColors.success
                                                            : (pet.status.toLowerCase() == 'rejected'
                                                                ? AppColors.error
                                                                : Colors.orange),
                                                        fontSize: 9,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        Icon(
                                          Icons.chevron_right_rounded,
                                          color: Colors.grey.shade400,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),

                    const SizedBox(height: 28),

                    // ═══════════════════════════════════════════
                    // TOP DOCTORS
                    // ═══════════════════════════════════════════
                    _SectionHeader(
                      title: 'Top Doctors',
                      trailing: '${doctors.length} available',
                    ),
                    const SizedBox(height: 12),

                    SizedBox(
                      height: 190,
                      child: doctors.isEmpty
                          ? Center(
                              child: Text(
                                'No doctors available',
                                style: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 14),
                              ),
                            )
                          : ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: doctors.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 14),
                              itemBuilder: (_, index) {
                                final doc = doctors[index];
                                final profile = doc['doctorProfile'];
                                final name =
                                    doc['full_name'] ?? 'Doctor';
                                final specialization =
                                    profile?['specialization'] ??
                                        'General';
                                final experience =
                                    profile?['experience_years'] ?? 0;
                                final availability =
                                    profile?['availability'] ?? '';
                                final profilePic =
                                    profile?['profile_pic'];

                                return GestureDetector(
                                  onTap: () => _showDoctorDetail(doc),
                                  child: Container(
                                    width: 170,
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius:
                                          BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withOpacity(0.06),
                                          blurRadius: 14,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      children: [
                                        // Doctor avatar
                                        Container(
                                          width: 60,
                                          height: 60,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient:
                                                const LinearGradient(
                                              colors: [
                                                AppColors.primary,
                                                Color(0xFF10B981)
                                              ],
                                              begin: Alignment.topLeft,
                                              end:
                                                  Alignment.bottomRight,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: AppColors.primary
                                                    .withOpacity(0.25),
                                                blurRadius: 10,
                                                offset:
                                                    const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          padding:
                                              const EdgeInsets.all(2.5),
                                          child: CircleAvatar(
                                            backgroundColor:
                                                Colors.white,
                                            backgroundImage: profilePic !=
                                                    null
                                                ? NetworkImage(
                                                    '${ApiConfig.serverBaseUrl}/uploads/$profilePic')
                                                : null,
                                            child: profilePic == null
                                                ? Text(
                                                    name.isNotEmpty
                                                        ? name[0]
                                                            .toUpperCase()
                                                        : 'D',
                                                    style:
                                                        const TextStyle(
                                                      fontSize: 20,
                                                      fontWeight:
                                                          FontWeight
                                                              .bold,
                                                      color: AppColors
                                                          .primary,
                                                    ),
                                                  )
                                                : null,
                                          ),
                                        ),
                                        const SizedBox(height: 10),

                                        Text(
                                          'Dr. $name',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                            color:
                                                AppColors.textPrimary,
                                          ),
                                          maxLines: 1,
                                          overflow:
                                              TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          specialization,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color:
                                                AppColors.textSecondary,
                                          ),
                                          maxLines: 1,
                                          overflow:
                                              TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 8),

                                        // Experience + availability
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                                Icons
                                                    .work_history_outlined,
                                                size: 12,
                                                color: Colors
                                                    .grey.shade500),
                                            const SizedBox(width: 4),
                                            Text(
                                              '$experience yrs',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors
                                                    .grey.shade600,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              width: 6,
                                              height: 6,
                                              decoration:
                                                  const BoxDecoration(
                                                color:
                                                    AppColors.success,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),

                    const SizedBox(height: 28),

                    // ═══════════════════════════════════════════
                    // UPCOMING APPOINTMENTS
                    // ═══════════════════════════════════════════
                    _SectionHeader(
                      title: 'Appointments',
                      trailing:
                          '${appointments.length} total',
                    ),
                    const SizedBox(height: 12),

                    appointments.isEmpty
                        ? Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(30),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border:
                                  Border.all(color: Colors.grey.shade200),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.calendar_today_outlined,
                                    size: 40,
                                    color: Colors.grey.shade400),
                                const SizedBox(height: 12),
                                Text(
                                  'No appointments yet',
                                  style: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 15),
                                ),
                              ],
                            ),
                          )
                        : Column(
                            children: List.generate(
                              appointments.length,
                              (index) {
                                final appt = appointments[index];
                                final sColor =
                                    _statusColor(appt.status);
                                final sIcon =
                                    _statusIcon(appt.status);
                                final isCompleted =
                                    appt.status.toLowerCase() ==
                                        'completed';

                                return Container(
                                  margin: const EdgeInsets.only(
                                      bottom: 14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius:
                                        BorderRadius.circular(18),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withOpacity(0.05),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      // Color bar
                                      Container(
                                        height: 4,
                                        decoration: BoxDecoration(
                                          color: sColor,
                                          borderRadius:
                                              const BorderRadius
                                                  .vertical(
                                            top: Radius.circular(18),
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                            const EdgeInsets.all(16),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment
                                                  .start,
                                          children: [
                                            // Row 1: Names + actions
                                            Row(
                                              children: [
                                                Container(
                                                  width: 42,
                                                  height: 42,
                                                  decoration:
                                                      BoxDecoration(
                                                    color: sColor
                                                        .withOpacity(
                                                            0.1),
                                                    borderRadius:
                                                        BorderRadius
                                                            .circular(
                                                                12),
                                                  ),
                                                  child: Icon(
                                                      Icons.pets,
                                                      color: sColor,
                                                      size: 20),
                                                ),
                                                const SizedBox(
                                                    width: 12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        appt.petName
                                                                .isNotEmpty
                                                            ? appt
                                                                .petName
                                                            : 'Unknown Pet',
                                                        style:
                                                            const TextStyle(
                                                          fontWeight:
                                                              FontWeight
                                                                  .bold,
                                                          fontSize:
                                                              15,
                                                          color: AppColors
                                                              .textPrimary,
                                                        ),
                                                      ),
                                                      const SizedBox(
                                                          height: 2),
                                                      Row(
                                                        children: [
                                                          const Icon(
                                                              Icons
                                                                  .person_outline,
                                                              size:
                                                                  13,
                                                              color: AppColors
                                                                  .textSecondary),
                                                          const SizedBox(
                                                              width:
                                                                  4),
                                                          Flexible(
                                                            child:
                                                                Text(
                                                              'Dr. ${appt.doctorName.isNotEmpty ? appt.doctorName : 'Unknown'}',
                                                              style:
                                                                  const TextStyle(
                                                                color:
                                                                    AppColors.textSecondary,
                                                                fontSize:
                                                                    13,
                                                              ),
                                                              maxLines:
                                                                  1,
                                                              overflow:
                                                                  TextOverflow.ellipsis,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                // Delete button
                                                GestureDetector(
                                                  onTap: () async {
                                                    bool success =
                                                        await AppointmentService
                                                            .deleteAppointment(
                                                      appt.appointmentId!,
                                                    );
                                                    if (success) {
                                                      appointments
                                                          .removeAt(
                                                              index);
                                                      setState(
                                                          () {});
                                                      ScaffoldMessenger
                                                              .of(
                                                                  context)
                                                          .showSnackBar(
                                                        SnackBar(
                                                          content:
                                                              const Text(
                                                                  'Appointment deleted'),
                                                          backgroundColor:
                                                              AppColors
                                                                  .success,
                                                          behavior:
                                                              SnackBarBehavior
                                                                  .floating,
                                                          shape: RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius.circular(10)),
                                                        ),
                                                      );
                                                    }
                                                  },
                                                  child: Container(
                                                    width: 34,
                                                    height: 34,
                                                    decoration:
                                                        BoxDecoration(
                                                      color: Colors.red
                                                          .shade50,
                                                      borderRadius:
                                                          BorderRadius
                                                              .circular(
                                                                  10),
                                                    ),
                                                    child: const Icon(
                                                      Icons
                                                          .delete_outline_rounded,
                                                      color:
                                                          Colors.red,
                                                      size: 17,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),

                                            const SizedBox(
                                                height: 12),

                                            // Row 2: Date, Time, Urgency
                                            Row(
                                              children: [
                                                _InfoChip(
                                                  icon: Icons
                                                      .calendar_today_outlined,
                                                  label: appt.date,
                                                  color:
                                                      AppColors.primary,
                                                ),
                                                const SizedBox(
                                                    width: 8),
                                                _InfoChip(
                                                  icon: Icons
                                                      .access_time_rounded,
                                                  label: appt.time,
                                                  color: const Color(
                                                      0xFF7C3AED),
                                                ),
                                                if (appt.urgency
                                                    .isNotEmpty) ...[
                                                  const SizedBox(
                                                      width: 8),
                                                  _InfoChip(
                                                    icon: Icons
                                                        .flag_outlined,
                                                    label:
                                                        appt.urgency,
                                                    color: appt.urgency
                                                                .toLowerCase() ==
                                                            'high'
                                                        ? AppColors
                                                            .error
                                                        : appt.urgency
                                                                    .toLowerCase() ==
                                                                'medium'
                                                            ? AppColors
                                                                .warning
                                                            : AppColors
                                                                .success,
                                                  ),
                                                ],
                                              ],
                                            ),

                                            // Issue
                                            if (appt.issue
                                                .isNotEmpty) ...[
                                              const SizedBox(
                                                  height: 10),
                                              Container(
                                                width:
                                                    double.infinity,
                                                padding:
                                                    const EdgeInsets
                                                        .all(10),
                                                decoration:
                                                    BoxDecoration(
                                                  color: const Color(
                                                      0xFFF5F6FA),
                                                  borderRadius:
                                                      BorderRadius
                                                          .circular(
                                                              10),
                                                ),
                                                child: Text(
                                                  appt.issue,
                                                  style:
                                                      const TextStyle(
                                                    fontSize: 13,
                                                    color:
                                                        AppColors
                                                            .textSecondary,
                                                    height: 1.4,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow
                                                          .ellipsis,
                                                ),
                                              ),
                                            ],

                                            const SizedBox(
                                                height: 12),

                                            // Status + prescription
                                            Row(
                                              children: [
                                                Container(
                                                  padding:
                                                      const EdgeInsets
                                                          .symmetric(
                                                    horizontal: 12,
                                                    vertical: 5,
                                                  ),
                                                  decoration:
                                                      BoxDecoration(
                                                    color: sColor
                                                        .withOpacity(
                                                            0.1),
                                                    borderRadius:
                                                        BorderRadius
                                                            .circular(
                                                                20),
                                                    border: Border.all(
                                                        color: sColor
                                                            .withOpacity(
                                                                0.25)),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize
                                                            .min,
                                                    children: [
                                                      Icon(sIcon,
                                                          color:
                                                              sColor,
                                                          size: 14),
                                                      const SizedBox(
                                                          width: 5),
                                                      Text(
                                                        appt.status
                                                            .toUpperCase(),
                                                        style:
                                                            TextStyle(
                                                          color:
                                                              sColor,
                                                          fontSize:
                                                              11,
                                                          fontWeight:
                                                              FontWeight
                                                                  .bold,
                                                          letterSpacing:
                                                              0.5,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                const Spacer(),
                                                if (isCompleted)
                                                  GestureDetector(
                                                    onTap: () {
                                                      Navigator
                                                          .push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) =>
                                                              ViewPrescriptionPage(
                                                            appointment:
                                                                appt,
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                    child: Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal:
                                                            12,
                                                        vertical: 6,
                                                      ),
                                                      decoration:
                                                          BoxDecoration(
                                                        color: AppColors
                                                            .primary,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                                    10),
                                                      ),
                                                      child:
                                                          const Row(
                                                        mainAxisSize:
                                                            MainAxisSize
                                                                .min,
                                                        children: [
                                                          Icon(
                                                            Icons
                                                                .description_outlined,
                                                            color: Colors
                                                                .white,
                                                            size:
                                                                14,
                                                          ),
                                                          SizedBox(
                                                              width:
                                                                  5),
                                                          Text(
                                                            'Prescription',
                                                            style:
                                                                TextStyle(
                                                              color: Colors
                                                                  .white,
                                                              fontSize:
                                                                  12,
                                                              fontWeight:
                                                                  FontWeight.w600,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                if (appt.status.toLowerCase() == 'accepted')
                                                  GestureDetector(
                                                    onTap: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) => ChatScreen(
                                                            appointmentId: appt.appointmentId!,
                                                            otherPersonName: appt.doctorName.isNotEmpty ? appt.doctorName : 'Doctor',
                                                            myRole: 'client',
                                                            myUserId: currentUser?.id ?? 0,
                                                            otherUserId: 0,
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                    child: Container(
                                                      padding: const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 6,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: AppColors.primary,
                                                        borderRadius: BorderRadius.circular(10),
                                                      ),
                                                      child: const Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [
                                                          Icon(
                                                            Icons.chat_rounded,
                                                            color: Colors.white,
                                                            size: 14,
                                                          ),
                                                          SizedBox(width: 5),
                                                          Text(
                                                            'Chat',
                                                            style: TextStyle(
                                                              color: Colors.white,
                                                              fontSize: 12,
                                                              fontWeight: FontWeight.w600,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                  ],
                ),
              ),
            ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// HELPER WIDGETS
// ═══════════════════════════════════════════════════════════════

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? trailing;
  const _SectionHeader({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 82,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _InfoChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _DoctorInfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DoctorInfoTile(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
