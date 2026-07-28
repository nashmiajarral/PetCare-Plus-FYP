import 'package:flutter/material.dart';
import 'package:petcare/screens/models/appointment_model.dart';
import 'package:petcare/screens/services/admin_service.dart';
import 'package:petcare/screens/services/api_services.dart';
import 'package:petcare/screens/data/current_user.dart';
import 'package:petcare/utils/app_colors.dart';
import 'package:petcare/config/api_config.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  List<Appointment> _all = [];
  List<Appointment> _filtered = [];
  String _selectedFilter = 'All';
  String _searchQuery = '';
  bool _isLoading = true;

  final List<String> _filters = ['All', 'Pending', 'Accepted', 'Completed', 'Rejected'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final data = await AdminService.getAllAppointments(authToken!);
    setState(() {
      _all = data;
      _applyFilter();
      _isLoading = false;
    });
  }

  void _applyFilter() {
    _filtered = _all.where((a) {
      final matchesStatus = _selectedFilter == 'All' ||
          a.status.toLowerCase() == _selectedFilter.toLowerCase();
      final matchesSearch = _searchQuery.isEmpty ||
          a.petName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          a.doctorName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          a.issue.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesStatus && matchesSearch;
    }).toList();
  }

  // ── Status helpers ──────────────────────────────────────
  Color _statusColor(String s) {
    switch (s.toLowerCase()) {
      case 'pending':   return const Color(0xFFF59E0B);
      case 'accepted':  return const Color(0xFF3B82F6);
      case 'completed': return const Color(0xFF10B981);
      case 'rejected':  return const Color(0xFFEF4444);
      default:          return Colors.grey;
    }
  }

  IconData _statusIcon(String s) {
    switch (s.toLowerCase()) {
      case 'pending':   return Icons.hourglass_top_rounded;
      case 'accepted':  return Icons.check_circle_outline_rounded;
      case 'completed': return Icons.task_alt_rounded;
      case 'rejected':  return Icons.cancel_outlined;
      default:          return Icons.help_outline;
    }
  }

  Color _urgencyColor(String u) {
    switch (u.toLowerCase()) {
      case 'high':   return const Color(0xFFEF4444);
      case 'medium': return const Color(0xFFF59E0B);
      default:       return const Color(0xFF10B981);
    }
  }

  // ── Delete ──────────────────────────────────────────────
  Future<void> _delete(Appointment appt, int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Appointment'),
        content: Text(
          'Delete appointment for ${appt.petName} with ${appt.doctorName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final success = await AdminService.deleteAppointment(appt.appointmentId!, authToken!);
    if (success) {
      setState(() {
        _all.removeWhere((a) => a.appointmentId == appt.appointmentId);
        _applyFilter();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(children: [
              Icon(Icons.check_circle, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text('Appointment deleted'),
            ]),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to delete appointment'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Summary counts
    final pending   = _all.where((a) => a.status.toLowerCase() == 'pending').length;
    final accepted  = _all.where((a) => a.status.toLowerCase() == 'accepted').length;
    final completed = _all.where((a) => a.status.toLowerCase() == 'completed').length;
    final rejected  = _all.where((a) => a.status.toLowerCase() == 'rejected').length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            const Icon(Icons.pets, color: AppColors.primary, size: 22),
            const SizedBox(width: 8),
            const Text(
              'PET',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
            const Text(
              'Care',
              style: TextStyle(
                color: Color(0xFF10B981),
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'APPT',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
            tooltip: 'Refresh',
            onPressed: _load,
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppColors.primary),
                  SizedBox(height: 16),
                  Text('Loading appointments…', style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _load,
              child: CustomScrollView(
                slivers: [

                  // ── Header ──────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Manage Appointments',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_all.length} total appointments',
                            style: const TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Stats Row ────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Row(
                        children: [
                          _StatChip(label: 'Pending',   count: pending,   color: const Color(0xFFF59E0B)),
                          const SizedBox(width: 8),
                          _StatChip(label: 'Accepted',  count: accepted,  color: const Color(0xFF3B82F6)),
                          const SizedBox(width: 8),
                          _StatChip(label: 'Done',      count: completed, color: const Color(0xFF10B981)),
                          const SizedBox(width: 8),
                          _StatChip(label: 'Rejected',  count: rejected,  color: const Color(0xFFEF4444)),
                        ],
                      ),
                    ),
                  ),

                  // ── Search bar ───────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          onChanged: (v) {
                            setState(() {
                              _searchQuery = v;
                              _applyFilter();
                            });
                          },
                          decoration: InputDecoration(
                            hintText: 'Search by pet, doctor, or issue…',
                            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                            prefixIcon: const Icon(Icons.search_rounded, color: Colors.grey),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ── Filter chips ─────────────────────────
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 52,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                        itemCount: _filters.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final f = _filters[i];
                          final selected = f == _selectedFilter;
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedFilter = f;
                                _applyFilter();
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                color: selected ? AppColors.primary : Colors.white,
                                border: Border.all(color: selected ? AppColors.primary : Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: Text(
                                f,
                                style: TextStyle(
                                  color: selected ? Colors.white : Colors.grey.shade600,
                                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // ── Empty state ──────────────────────────
                  if (_filtered.isEmpty)
                    SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.calendar_today_outlined,
                                size: 60, color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'No results for "$_searchQuery"'
                                  : 'No $_selectedFilter appointments',
                              style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // ── Appointment cards ────────────────────
                  if (_filtered.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => _AppointmentCard(
                            appt: _filtered[i],
                            statusColor: _statusColor(_filtered[i].status),
                            statusIcon: _statusIcon(_filtered[i].status),
                            urgencyColor: _urgencyColor(_filtered[i].urgency),
                            onDelete: () => _delete(_filtered[i], i),
                          ),
                          childCount: _filtered.length,
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// STAT CHIP
// ─────────────────────────────────────────────────────────────
class _StatChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _StatChip({required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// APPOINTMENT CARD
// ─────────────────────────────────────────────────────────────
class _AppointmentCard extends StatelessWidget {
  final Appointment appt;
  final Color statusColor;
  final Color urgencyColor;
  final IconData statusIcon;
  final VoidCallback onDelete;

  const _AppointmentCard({
    required this.appt,
    required this.statusColor,
    required this.statusIcon,
    required this.urgencyColor,
    required this.onDelete,
  });

  String _getFormattedImageUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    try {
      final baseUri = Uri.parse(ApiService.baseUrl);
      final host = baseUri.host;
      return url.replaceAll('localhost', host).replaceAll('127.0.0.1', host);
    } catch (_) {
      return url.replaceAll('localhost', ApiConfig.serverIp);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [

          // ── Top color bar ──
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Row 1: Names + Delete ──
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Pet image or icon
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: appt.petImageUrl != null && appt.petImageUrl!.isNotEmpty
                            ? Image.network(
                                _getFormattedImageUrl(appt.petImageUrl),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.pets,
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                              )
                            : const Icon(Icons.pets, color: AppColors.primary, size: 22),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appt.petName.isNotEmpty ? appt.petName : 'Unknown Pet',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(Icons.person_outline, size: 13, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(
                                'Dr. ${appt.doctorName.isNotEmpty ? appt.doctorName : 'Unknown'}',
                                style: const TextStyle(color: Colors.grey, fontSize: 13),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Delete button
                    GestureDetector(
                      onTap: onDelete,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.delete_outline_rounded,
                            color: Colors.red, size: 18),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFFF0F0F0)),
                const SizedBox(height: 14),

                // ── Row 2: Date / Time / Urgency ──
                Row(
                  children: [
                    _InfoPill(
                      icon: Icons.calendar_today_outlined,
                      label: appt.date,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    _InfoPill(
                      icon: Icons.access_time_rounded,
                      label: appt.time,
                      color: Colors.purple,
                    ),
                    const SizedBox(width: 8),
                    _InfoPill(
                      icon: Icons.flag_outlined,
                      label: appt.urgency.isEmpty ? 'N/A' : appt.urgency,
                      color: urgencyColor,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // ── Issue ──
                if (appt.issue.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F6FA),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.notes_rounded, size: 14, color: Colors.grey),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            appt.issue,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // ── Prescription (if exists) ──
                if (appt.prescription != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5), // Light emerald/green background
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFD1FAE5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.description_outlined, size: 16, color: Color(0xFF059669)),
                            const SizedBox(width: 6),
                            const Text(
                              'Prescription Prescribed',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF059669),
                              ),
                            ),
                            const Spacer(),
                            if (appt.prescription!.date.isNotEmpty)
                              Text(
                                appt.prescription!.date.length > 10
                                    ? appt.prescription!.date.substring(0, 10)
                                    : appt.prescription!.date,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF059669),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          appt.prescription!.details,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF065F46),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),

                // ── Status badge ──
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: statusColor.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(statusIcon, color: statusColor, size: 14),
                          const SizedBox(width: 6),
                          Text(
                            appt.status.toUpperCase(),
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    if (appt.appointmentId != null)
                      Text(
                        '#${appt.appointmentId}',
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// INFO PILL
// ─────────────────────────────────────────────────────────────
class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _InfoPill({required this.icon, required this.label, required this.color});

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
          Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
