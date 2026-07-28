import 'package:flutter/material.dart';
import 'package:petcare/screens/services/api_services.dart';
import 'package:petcare/screens/models/pet_model.dart';
import 'package:petcare/utils/app_colors.dart';
import 'package:petcare/config/api_config.dart';

class PetApprovalPage extends StatefulWidget {
  const PetApprovalPage({super.key});

  @override
  State<PetApprovalPage> createState() => _PetApprovalPageState();
}

class _PetApprovalPageState extends State<PetApprovalPage> {
  List<dynamic> _pendingPets = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPendingPets();
  }

  Future<void> _loadPendingPets() async {
    setState(() => _isLoading = true);
    final data = await ApiService.getPendingPets();
    setState(() {
      _pendingPets = data;
      _isLoading = false;
    });
  }

  Future<void> _processApproval(int petId, String status) async {
    final success = await ApiService.updatePetStatus(petId, status);
    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Pet successfully ${status}!'),
          backgroundColor: status == 'approved' ? AppColors.success : AppColors.error,
          behavior: SnackBarBehavior.floating,
        ));
      }
      _loadPendingPets();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Failed to update status. Please try again.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
  }

  String? _resolveImageUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('http')) return url;
    return '${ApiConfig.serverBaseUrl}/uploads/$url';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Pending Pet Approvals"),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _loadPendingPets,
              color: AppColors.primary,
              child: _pendingPets.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _pendingPets.length,
                      itemBuilder: (_, index) {
                        final petData = _pendingPets[index];
                        final owner = petData['owner'] ?? {};
                        final ownerName = owner['full_name'] ?? 'Unknown User';
                        final ownerEmail = owner['email'] ?? '';

                        final pet = Pet.fromJson(petData);

                        return _buildPetCard(pet, ownerName, ownerEmail);
                      },
                    ),
            ),
    );
  }

  Widget _buildPetCard(Pet pet, String ownerName, String ownerEmail) {
    final resolvedUrl = _resolveImageUrl(pet.imageUrl);
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      shadowColor: Colors.black12,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Pet Image or Placeholder
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.accent,
                    image: resolvedUrl != null
                        ? DecorationImage(image: NetworkImage(resolvedUrl), fit: BoxFit.cover)
                        : null,
                  ),
                  child: resolvedUrl == null
                      ? const Icon(Icons.pets, color: AppColors.primary, size: 28)
                      : null,
                ),
                const SizedBox(width: 14),
                // Pet Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pet.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${pet.type} • ${pet.breed} • ${pet.gender}',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Age: ${pet.age} yrs • Weight: ${pet.weight} kg',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),
            // Owner Info
            Row(
              children: [
                const Icon(Icons.person_outline_rounded, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Text(
                  'Added by: $ownerName ($ownerEmail)',
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _processApproval(pet.petId!, 'rejected'),
                    icon: const Icon(Icons.cancel_outlined, size: 18),
                    label: const Text('Reject'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _processApproval(pet.petId!, 'approved'),
                    icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                    label: const Text('Approve'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.pets_rounded, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 14),
          Text(
            'All caught up!',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'No pending pet approvals at the moment.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
