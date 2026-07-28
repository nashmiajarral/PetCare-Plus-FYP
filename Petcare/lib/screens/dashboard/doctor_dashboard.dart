import 'package:flutter/material.dart';
import 'package:petcare/utils/app_colors.dart';
import 'package:petcare/screens/splash/splash_screen.dart';
import 'package:petcare/screens/data/current_user.dart';
import 'package:petcare/screens/doctor/DoctorDetailPage.dart';
import 'package:petcare/screens/appointment/doctor_appointments_screen.dart';
import 'package:petcare/screens/services/appointment_service.dart';
import 'package:petcare/screens/models/appointment_model.dart';
import 'package:petcare/screens/models/doctor_model.dart';
import 'package:petcare/screens/services/doctor_profile_service.dart';
import 'package:petcare/config/api_config.dart';

class DoctorDashboard extends StatefulWidget {
  const DoctorDashboard({super.key});

  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard>
    with SingleTickerProviderStateMixin {
  List<Appointment> doctorAppointments = [];
  DoctorModel? currentDoctorDetails;
  bool isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => isLoading = true);
    await Future.wait([
      _loadAppointments(),
      _loadProfile(),
    ]);
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _loadAppointments() async {
    final data = await AppointmentService.getDoctorAppointments();
    if (mounted) setState(() => doctorAppointments = data);
  }

  Future<void> _loadProfile() async {
    final data = await ProfileService.getDoctorProfile();
    if (mounted) setState(() => currentDoctorDetails = data);
  }

  // Filtered appointment lists
  List<Appointment> get _pending =>
      doctorAppointments.where((a) => a.status == 'pending').toList();
  List<Appointment> get _accepted =>
      doctorAppointments.where((a) => a.status == 'accepted').toList();
  List<Appointment> get _completed =>
      doctorAppointments.where((a) => a.status == 'completed').toList();

  // Urgency colour
  Color _urgencyColor(String urgency) {
    switch (urgency.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  // Resolved doctor name — prefer profile data, fall back to currentUser
  String get _doctorName {
    final fromProfile = currentDoctorDetails?.name;
    if (fromProfile != null && fromProfile.isNotEmpty) return fromProfile;
    final fromUser = currentUser?.name;
    if (fromUser != null && fromUser.isNotEmpty) return fromUser;
    return 'Doctor';
  }

  String? get _profilePicUrl {
    final pic = currentDoctorDetails?.profilePic;
    if (pic == null || pic.isEmpty) return null;
    // Already a full URL
    if (pic.startsWith('http')) return pic;
    return '${ApiConfig.serverBaseUrl}/uploads/$pic';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : NestedScrollView(
              headerSliverBuilder: (context, _) => [
                SliverAppBar(
                  expandedHeight: 220,
                  pinned: true,
                  backgroundColor: AppColors.primary,
                  surfaceTintColor: AppColors.primary,
                  automaticallyImplyLeading: false,
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                      tooltip: 'Refresh',
                      onPressed: _load,
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout_rounded, color: Colors.white),
                      onPressed: () {
                        currentUser = null;
                        currentDoctorDetails = null;
                        authToken = null;
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const SplashScreen()),
                          (r) => false,
                        );
                      },
                    ),
                    const SizedBox(width: 4),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: _buildHeroHeader(null),
                  ),
                  bottom: TabBar(
                    controller: _tabController,
                    indicatorColor: Colors.white,
                    indicatorWeight: 3,
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white60,
                    labelStyle: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13),
                    tabs: [
                      Tab(text: 'Pending (${_pending.length})'),
                      Tab(text: 'Active (${_accepted.length})'),
                      Tab(text: 'Done (${_completed.length})'),
                    ],
                  ),
                ),
              ],
              body: TabBarView(
                controller: _tabController,
                children: [
                  _AppointmentList(
                    appointments: _pending,
                    emptyMessage: 'No pending appointments',
                    emptyIcon: Icons.hourglass_empty_rounded,
                    onRefresh: _load,
                    buildCard: (appt) => _buildPendingCard(appt),
                  ),
                  _AppointmentList(
                    appointments: _accepted,
                    emptyMessage: 'No active appointments',
                    emptyIcon: Icons.calendar_today_outlined,
                    onRefresh: _load,
                    buildCard: (appt) => _buildAcceptedCard(appt),
                  ),
                  _AppointmentList(
                    appointments: _completed,
                    emptyMessage: 'No completed appointments yet',
                    emptyIcon: Icons.check_circle_outline_rounded,
                    onRefresh: _load,
                    buildCard: (appt) => _buildCompletedCard(appt),
                  ),
                ],
              ),
            ),
    );
  }

  // ── Hero header ──────────────────────────────
  Widget _buildHeroHeader(String? _ignored) {
    final picUrl = _profilePicUrl;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, Color(0xFF10B981)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 12),
      child: Row(
        children: [
          // Avatar
          GestureDetector(
            onTap: currentUser == null ? null : () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DoctorDetailPage(
                  doctor: currentUser!,
                  doctorDetails: currentDoctorDetails,
                ),
              ),
            ).then((_) => _loadProfile()),
            child: Stack(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    color: Colors.white24,
                  ),
                  child: ClipOval(
                    child: picUrl != null
                        ? Image.network(
                            picUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (_, child, progress) =>
                                progress == null ? child : _avatarFallback(),
                            errorBuilder: (_, __, ___) => _avatarFallback(),
                          )
                        : _avatarFallback(),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppColors.primary, width: 1.5),
                    ),
                    child: const Icon(Icons.edit,
                        size: 12, color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // Name + specialty + stats
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Dr. $_doctorName',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  (currentDoctorDetails?.specialization.isNotEmpty == true)
                      ? currentDoctorDetails!.specialization
                      : 'Veterinarian',
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 8),
                // Mini stats row
                Row(
                  children: [
                    _miniStat(
                        Icons.schedule_rounded,
                        '${doctorAppointments.length}',
                        'Total'),
                    const SizedBox(width: 16),
                    _miniStat(Icons.check_circle_outline_rounded,
                        '${_completed.length}', 'Done'),
                    const SizedBox(width: 16),
                    _miniStat(Icons.hourglass_top_rounded,
                        '${_pending.length}', 'Pending'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatarFallback() {
    final initial = currentUser?.name.isNotEmpty == true
        ? currentUser!.name[0].toUpperCase()
        : 'D';
    return Container(
      color: Colors.white24,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
            color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _miniStat(IconData icon, String value, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white70),
        const SizedBox(width: 4),
        Text(
          '$value $label',
          style: const TextStyle(color: Colors.white, fontSize: 11),
        ),
      ],
    );
  }

  // ── PENDING card ─────────────────────────────
  Widget _buildPendingCard(Appointment appt) {
    return _AppointmentCard(
      appt: appt,
      urgencyColor: _urgencyColor(appt.urgency),
      statusColor: Colors.orange,
      statusLabel: 'Pending',
      statusIcon: Icons.hourglass_top_rounded,
      actions: Row(
        children: [
          Expanded(
            child: _actionButton(
              label: 'Accept',
              icon: Icons.check_rounded,
              color: Colors.green,
              onTap: () async {
                final ok = await AppointmentService.updateAppointmentStatus(
                    appointmentId: appt.appointmentId!, status: 'accepted');
                if (ok) {
                  await _loadAppointments();
                  _showSnack('Appointment accepted ✓', Colors.green);
                  _tabController.animateTo(1);
                }
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _actionButton(
              label: 'Reject',
              icon: Icons.close_rounded,
              color: Colors.red,
              onTap: () async {
                final ok = await AppointmentService.updateAppointmentStatus(
                    appointmentId: appt.appointmentId!, status: 'rejected');
                if (ok) {
                  await _loadAppointments();
                  _showSnack('Appointment rejected', Colors.red);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── ACCEPTED card ────────────────────────────
  Widget _buildAcceptedCard(Appointment appt) {
    return _AppointmentCard(
      appt: appt,
      urgencyColor: _urgencyColor(appt.urgency),
      statusColor: AppColors.primary,
      statusLabel: 'Active',
      statusIcon: Icons.event_available_rounded,
      actions: SizedBox(
        width: double.infinity,
        child: _actionButton(
          label: 'Write Prescription',
          icon: Icons.medical_services_outlined,
          color: AppColors.primary,
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    DoctorAppointmentsScreen(appointment: appt),
              ),
            );
            await _loadAppointments();
          },
        ),
      ),
    );
  }

  // ── COMPLETED card ───────────────────────────
  Widget _buildCompletedCard(Appointment appt) {
    return _AppointmentCard(
      appt: appt,
      urgencyColor: _urgencyColor(appt.urgency),
      statusColor: Colors.green,
      statusLabel: 'Completed',
      statusIcon: Icons.check_circle_rounded,
      actions: const SizedBox.shrink(),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      ),
    );
  }

  void _showSnack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }
}

// ── Reusable appointment list widget ─────────
class _AppointmentList extends StatelessWidget {
  final List<Appointment> appointments;
  final String emptyMessage;
  final IconData emptyIcon;
  final Future<void> Function() onRefresh;
  final Widget Function(Appointment) buildCard;

  const _AppointmentList({
    required this.appointments,
    required this.emptyMessage,
    required this.emptyIcon,
    required this.onRefresh,
    required this.buildCard,
  });

  @override
  Widget build(BuildContext context) {
    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(emptyIcon, size: 60, color: Colors.grey.shade300),
            const SizedBox(height: 14),
            Text(emptyMessage,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 15)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: appointments.length,
        itemBuilder: (_, i) => buildCard(appointments[i]),
      ),
    );
  }
}

// ── Appointment card ──────────────────────────
class _AppointmentCard extends StatelessWidget {
  final Appointment appt;
  final Color urgencyColor;
  final Color statusColor;
  final String statusLabel;
  final IconData statusIcon;
  final Widget actions;

  const _AppointmentCard({
    required this.appt,
    required this.urgencyColor,
    required this.statusColor,
    required this.statusLabel,
    required this.statusIcon,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
        children: [
          // ── Header ──
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: Pet name + status badge
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, Color(0xFF10B981)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: appt.petImageUrl != null && appt.petImageUrl!.isNotEmpty
                            ? Image.network(
                                appt.petImageUrl!.replaceAll('localhost', ApiConfig.serverIp),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(Icons.pets, color: Colors.white, size: 22),
                              )
                            : const Icon(Icons.pets, color: Colors.white, size: 22),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appt.petName.isNotEmpty
                                ? appt.petName
                                : 'Unknown Pet',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Owner: ${appt.doctorName.isNotEmpty ? appt.doctorName : "—"}',
                            style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(statusIcon, size: 12, color: statusColor),
                          const SizedBox(width: 4),
                          Text(
                            statusLabel,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: statusColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Info chips
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    _chip(Icons.calendar_today_outlined, appt.date),
                    _chip(Icons.access_time_rounded, appt.time),
                    _chip(
                      Icons.warning_amber_rounded,
                      appt.urgency.isNotEmpty ? appt.urgency : 'Normal',
                      color: urgencyColor,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Issue
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Issue / Complaint',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        appt.issue.isNotEmpty ? appt.issue : '—',
                        style: const TextStyle(
                            fontSize: 14, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Action buttons
                actions,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: (color ?? AppColors.primary).withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color ?? AppColors.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
                fontSize: 12,
                color: color ?? AppColors.primary,
                fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
