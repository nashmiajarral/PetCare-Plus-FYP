import 'package:flutter/material.dart';
import '../auth/login_page.dart';
import '../auth/signup_page.dart';
import '../../utils/app_colors.dart';
import '../services/appointment_service.dart';
import '../services/api_services.dart';
import 'package:petcare/config/api_config.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  // Scroll Keys
  final GlobalKey _homeKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _servicesKey = GlobalKey();
  final GlobalKey _findDoctorKey = GlobalKey();
  final GlobalKey _urgencyKey = GlobalKey();

  // Doctor Data
  List<dynamic> _doctors = [];
  bool _isLoadingDoctors = true;
  String _searchQuery = "";
  String _selectedFilter = "Doctor Name"; // Symptom, Specialty, Doctor Name

  // Controls how many doctors are shown (max 4 by default)
  bool _showAllDoctors = false;
  static const int _maxDoctorsPreview = 4;

  @override
  void initState() {
    super.initState();
    _fetchDoctors();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchDoctors() async {
    try {
      final list = await AppointmentService.getDoctors();
      if (mounted) {
        setState(() {
          _doctors = list;
          _isLoadingDoctors = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingDoctors = false;
        });
      }
    }
  }

  String _getBackendUrl() {
    try {
      final uri = Uri.parse(ApiService.baseUrl);
      return "${uri.scheme}://${uri.host}:${uri.port}";
    } catch (e) {
      return ApiConfig.serverBaseUrl;
    }
  }

  void _scrollToSection(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    }
  }

  List<dynamic> _getFilteredDoctors() {
    if (_searchQuery.isEmpty) return _doctors;
    final query = _searchQuery.toLowerCase();
    return _doctors.where((doc) {
      final name = (doc['full_name'] ?? '').toString().toLowerCase();
      final profile = doc['doctorProfile'] ?? {};
      final spec = (profile['specialization'] ?? '').toString().toLowerCase();

      if (_selectedFilter == "Doctor Name") {
        return name.contains(query);
      } else if (_selectedFilter == "Specialty") {
        return spec.contains(query);
      } else {
        // Symptom mapping to specialization or general name check
        return spec.contains(query) || name.contains(query);
      }
    }).toList();
  }

  // ── Show Doctor Detail Dialog ──
  void _showDoctorDetail(dynamic doc) {
    final name = doc['full_name'] ?? 'Doctor';
    final profile = doc['doctorProfile'] ?? {};
    final specialization = profile['specialization'] ?? 'General Vet';
    final experience = profile['experience_years'] ?? 0;
    final availability = profile['availability'] ?? 'Available';
    final profilePic = profile['profile_pic'];
    final description = profile['description'] ?? 'Professional veterinary care specialist dedicated to pet health and well-being.';
    final phone = doc['phone'] ?? 'Log in to view';
    final email = doc['email'] ?? 'Log in to view';

    showDialog(
      context: context,
      builder: (context) {
        final backendUrl = _getBackendUrl();
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 10,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 450),
            width: MediaQuery.of(context).size.width * 0.9,
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Top header / close button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  // Doctor Photo
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 3),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(50),
                      child: profilePic != null
                          ? Image.network(
                              '$backendUrl/uploads/$profilePic',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                  Icons.person,
                                  size: 50,
                                  color: AppColors.primary),
                            )
                          : const Icon(Icons.person,
                              size: 50, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Dr. $name",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Specialty badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      specialization,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Experience & Availability
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.work_outline, color: Colors.grey, size: 18),
                          const SizedBox(width: 4),
                          Text("$experience Years Exp",
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        ],
                      ),
                      // Row(
                      //   children: [
                      //     const Icon(Icons.access_time, color: Colors.grey, size: 18),
                      //     const SizedBox(width: 4),
                      //     Text(availability,
                      //         style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      //   ],
                      // ),
                    ],
                  ),
                  const Divider(height: 30),
                  // About
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "About Specialist",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    textAlign: TextAlign.justify,
                  ),
                  const SizedBox(height: 16),
                  // Contact (Blurred/Locked)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.phone, size: 16, color: Colors.grey),
                            const SizedBox(width: 8),
                            Text("Phone: $phone",
                                style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.email, size: 16, color: Colors.grey),
                            const SizedBox(width: 8),
                            Text("Email: $email",
                                style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Book appointment / Login
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginPage()),
                        );
                      },
                      child: const Text(
                        "Login to Book Appointment",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 800;

    int doctorGridCount = screenWidth > 1200
        ? 4
        : screenWidth > 800
            ? 3
            : screenWidth > 550
                ? 2
                : 1;

    final double childAspectRatio = screenWidth > 1200
        ? 0.85
        : screenWidth > 800
            ? 0.85
            : screenWidth > 550
                ? 0.85
                : 1.3;

    final filteredDoctors = _getFilteredDoctors();

    // Only show up to 4 doctors unless the user expanded the list
    final displayedDoctors = _showAllDoctors
        ? filteredDoctors
        : filteredDoctors.take(_maxDoctorsPreview).toList();

    final bool hasMoreDoctors = filteredDoctors.length > _maxDoctorsPreview;

    return Scaffold(
      backgroundColor: AppColors.background,
      key: _homeKey,
      drawer: isMobile
          ? Drawer(
              child: Container(
                color: Colors.white,
                child: Column(
                  children: [
                    DrawerHeader(
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.pets, color: AppColors.primary, size: 32),
                          const SizedBox(width: 8),
                          const Text(
                            "PET",
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Text(
                            "Care",
                            style: TextStyle(
                              color: Color(0xFF10B981),
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _drawerItem(context, "Home", Icons.home, () {
                      Navigator.pop(context);
                      _scrollToSection(_homeKey);
                    }),
                    _drawerItem(context, "About", Icons.info, () {
                      Navigator.pop(context);
                      _scrollToSection(_aboutKey);
                    }),
                    _drawerItem(context, "Services", Icons.medical_services, () {
                      Navigator.pop(context);
                      _scrollToSection(_servicesKey);
                    }),
                    _drawerItem(context, "Find Doctor", Icons.person_search, () {
                      Navigator.pop(context);
                      _scrollToSection(_findDoctorKey);
                    }),
                    _drawerItem(context, "Urgency Guide", Icons.warning, () {
                      Navigator.pop(context);
                      _scrollToSection(_urgencyKey);
                    }),
                    _drawerItem(context, "Join as Vet", Icons.work, () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SignupPage()),
                      );
                    }),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                side: const BorderSide(color: AppColors.primary, width: 1.5),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const LoginPage()),
                                );
                              },
                              child: const Text("Login", style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const SignupPage()),
                                );
                              },
                              child: const Text(
                                "Sign Up",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
      // ================= APP BAR =================
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 1,
        titleSpacing: isMobile ? 8 : 24,
        iconTheme: const IconThemeData(color: AppColors.primary),
        title: Row(
          children: [
            const Icon(Icons.pets, color: AppColors.primary, size: 28),
            const SizedBox(width: 6),
            const Text(
              "PET",
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Text(
              "Care",
              style: TextStyle(
                color: Color(0xFF10B981), // Emerald green
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: isMobile
            ? null
            : [
                // Navigation Links
                _navLink("Home", () => _scrollToSection(_homeKey)),
                _navLink("About", () => _scrollToSection(_aboutKey)),
                _navLink("Services", () => _scrollToSection(_servicesKey)),
                _navLink("Find Doctor", () => _scrollToSection(_findDoctorKey)),
                _navLink("Urgency Guide", () => _scrollToSection(_urgencyKey)),
                _navLink("Join as Vet", () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SignupPage()),
                  );
                }),
                const SizedBox(width: 20),
                // Outlined Login Button
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary, width: 1.5),
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                  ),
                  child: const Text("Login", style: TextStyle(fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 12),
                // Filled Signup Button
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SignupPage()),
                  ),
                  child: const Text(
                    "Sign Up",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 24),
              ],
      ),

      // ================= BODY =================
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: [
            // ================= HERO SECTION (with cats.jpg background) =================
            Stack(
              children: [
                // Background image
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/cats.jpg',
                    fit: BoxFit.cover,
                  ),
                ),
                // Dark overlay so text stays readable over the photo
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.45),
                  ),
                ),
                // Foreground content
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16 : 40,
                    vertical: isMobile ? 40 : 80,
                  ),
                  child: Column(
                    children: [
                      Text(
                        "FIND THE BEST DOCTORS",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 24 : 40,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Search by specialties or Doctor name",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: isMobile ? 13 : 16,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 36),

                      // ── Search Bar Widget ──
                      Container(
                        constraints: const BoxConstraints(maxWidth: 750),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(50),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: Row(
                            children: [
                              // Dropdown selector
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  setState(() {
                                    _selectedFilter = value;
                                  });
                                },
                                child: Container(
                                  height: isMobile ? 40 : 48,
                                  padding: EdgeInsets.symmetric(horizontal: isMobile ? 10 : 16),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.filter_list, color: Colors.white, size: isMobile ? 14 : 18),
                                      const SizedBox(width: 4),
                                      Text(
                                        isMobile
                                            ? (_selectedFilter == "Doctor Name" ? "Doctor" : _selectedFilter)
                                            : _selectedFilter,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: isMobile ? 11 : 14,
                                        ),
                                      ),
                                      const Icon(Icons.arrow_drop_down, color: Colors.white, size: 16),
                                    ],
                                  ),
                                ),
                                itemBuilder: (_) => const [
                                  // PopupMenuItem(value: "Symptom", child: Text("Symptom")),
                                  PopupMenuItem(value: "Specialty", child: Text("Specialty")),
                                  PopupMenuItem(value: "Doctor Name", child: Text("Doctor Name")),
                                ],
                              ),
                              // Text input field
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: isMobile ? 8 : 16),
                                  child: TextField(
                                    controller: _searchController,
                                    decoration: InputDecoration(
                                      hintText: isMobile ? "Search..." : "e.g. limping, vomiting, seizures...",
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      fillColor: Colors.transparent,
                                      filled: false,
                                      contentPadding: EdgeInsets.zero,
                                      isDense: true,
                                    ),
                                    style: TextStyle(fontSize: isMobile ? 14 : 15),
                                    onChanged: (value) {
                                      setState(() {
                                        _searchQuery = value;
                                      });
                                    },
                                  ),
                                ),
                              ),
                              // Search Button
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _searchQuery = _searchController.text;
                                  });
                                },
                                child: Container(
                                  height: isMobile ? 40 : 48,
                                  width: isMobile ? 40 : 48,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.search, color: Colors.white, size: isMobile ? 18 : 20),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 48),

                      // ================= OUR DOCTORS SECTION =================
                      Text(
                        "HOW CAN WE HELP YOU TODAY?",
                        key: _findDoctorKey,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Top-rated veterinarians ready to help your pet",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),

                      _isLoadingDoctors
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(24.0),
                                child: CircularProgressIndicator(color: Colors.white),
                              ),
                            )
                          : filteredDoctors.isEmpty
                              ? Container(
                                  padding: const EdgeInsets.symmetric(vertical: 24),
                                  child: Text(
                                    "No approved veterinarians available yet.",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                )
                              : Container(
                                  constraints: const BoxConstraints(maxWidth: 1100),
                                  child: Column(
                                    children: [
                                      GridView.builder(
                                        shrinkWrap: true,
                                        physics: const NeverScrollableScrollPhysics(),
                                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: doctorGridCount,
                                          crossAxisSpacing: 16,
                                          mainAxisSpacing: 16,
                                          childAspectRatio: childAspectRatio,
                                        ),
                                        itemCount: displayedDoctors.length,
                                        itemBuilder: (context, index) {
                                          final doc = displayedDoctors[index];
                                          final name = doc['full_name'] ?? 'Doctor';
                                          final profile = doc['doctorProfile'] ?? {};
                                          final spec = profile['specialization'] ?? 'General Vet';
                                          final exp = profile['experience_years'] ?? 0;
                                          final pic = profile['profile_pic'];

                                          final backendUrl = _getBackendUrl();

                                          return GestureDetector(
                                            onTap: () => _showDoctorDetail(doc),
                                            child: Card(
                                              elevation: 4,
                                              shadowColor: Colors.black.withOpacity(0.15),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(16),
                                              ),
                                              child: Container(
                                                padding: const EdgeInsets.all(16),
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius: BorderRadius.circular(16),
                                                ),
                                                child: Column(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    // Photo circle
                                                    Container(
                                                      width: 70,
                                                      height: 70,
                                                      decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        border: Border.all(
                                                          color: const Color.fromARGB(255, 17, 160, 129),
                                                          width: 2.5,
                                                        ),
                                                      ),
                                                      child: ClipRRect(
                                                        borderRadius: BorderRadius.circular(35),
                                                        child: pic != null
                                                            ? Image.network(
                                                                '$backendUrl/uploads/$pic',
                                                                fit: BoxFit.cover,
                                                                errorBuilder: (_, __, ___) =>
                                                                    const Icon(Icons.person,
                                                                        size: 36,
                                                                        color: AppColors.primary),
                                                              )
                                                            : const Icon(Icons.person,
                                                                size: 36,
                                                                color: AppColors.primary),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 12),
                                                    Text(
                                                      "Dr. $name",
                                                      style: const TextStyle(
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 15,
                                                        color: AppColors.textPrimary,
                                                      ),
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      spec,
                                                      style: const TextStyle(
                                                        color: AppColors.primary,
                                                        fontWeight: FontWeight.w600,
                                                        fontSize: 12,
                                                      ),
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      "$exp years experience",
                                                      style: const TextStyle(
                                                        color: AppColors.textSecondary,
                                                        fontSize: 11,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),

                                      // ── View More / Show Less arrow button ──
                                      if (hasMoreDoctors)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 24),
                                          child: GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                _showAllDoctors = !_showAllDoctors;
                                              });
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 22, vertical: 12),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(30),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black.withOpacity(0.12),
                                                    blurRadius: 10,
                                                    offset: const Offset(0, 4),
                                                  ),
                                                ],
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    _showAllDoctors ? "Show Less" : "View More Doctors",
                                                    style: const TextStyle(
                                                      color: AppColors.primary,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Icon(
                                                    _showAllDoctors
                                                        ? Icons.keyboard_arrow_up_rounded
                                                        : Icons.keyboard_arrow_down_rounded,
                                                    color: AppColors.primary,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                    ],
                  ),
                ),
              ],
            ),

            // ================= SERVICES SECTION =================
            Container(
              key: _servicesKey,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
              color: Colors.white,
              child: Column(
                children: [
                  const Text(
                    "OUR SERVICES",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: const Text(
                      "We provide comprehensive veterinary care services to keep your beloved pets healthy and happy. Our experienced team is dedicated to providing the best possible care.",
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Service cards row
                  Wrap(
                    spacing: 24,
                    runSpacing: 24,
                    alignment: WrapAlignment.center,
                    children: [
                      _serviceCard(
                        title: "General Checkups and Prescriptions from Authentic Doctors",
                        desc: "Comprehensive health examinations for your pets to ensure they stay healthy and happy.",
                        price: "Free",
                        icon: Icons.healing_rounded,
                      ),
                      _serviceCard(
                        title: "AI Symptom Checker",
                        desc: "Get instant veterinary insights and urgency assessments for your pet's symptoms powered by AI.",
                        price: "Free to Use",
                        icon: Icons.health_and_safety_rounded,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ================= URGENCY GUIDE SECTION =================
            Container(
              key: _urgencyKey,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 24),
              color: Colors.grey.shade50,
              child: Column(
                children: [
                  // Urgency card
                  Container(
                    constraints: const BoxConstraints(maxWidth: 950),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "URGENCY GUIDE",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textSecondary,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 20),
                        isMobile
                            ? Column(
                                children: [
                                  _urgencyItem(
                                    title: "Routine",
                                    desc: "Non-urgent, schedule when convenient",
                                    color: const Color(0xFF10B981),
                                    icon: Icons.check_circle_rounded,
                                  ),
                                  const Divider(height: 24),
                                  _urgencyItem(
                                    title: "Monitor",
                                    desc: "Monitor closely, see vet soon",
                                    color: const Color(0xFF0D9488),
                                    icon: Icons.access_time_filled_rounded,
                                  ),
                                  const Divider(height: 24),
                                  _urgencyItem(
                                    title: "Urgent",
                                    desc: "See a vet within 24 hours",
                                    color: const Color(0xFFF97316),
                                    icon: Icons.warning_rounded,
                                  ),
                                  const Divider(height: 24),
                                  _urgencyItem(
                                    title: "Emergency",
                                    desc: "Go to emergency care immediately",
                                    color: const Color(0xFFEF4444),
                                    icon: Icons.error_rounded,
                                  ),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: _urgencyItem(
                                      title: "Routine",
                                      desc: "Non-urgent, schedule when convenient",
                                      color: const Color(0xFF10B981),
                                      icon: Icons.check_circle_rounded,
                                    ),
                                  ),
                                  Expanded(
                                    child: _urgencyItem(
                                      title: "Monitor",
                                      desc: "Monitor closely, see vet soon",
                                      color: const Color(0xFF0D9488),
                                      icon: Icons.access_time_filled_rounded,
                                    ),
                                  ),
                                  Expanded(
                                    child: _urgencyItem(
                                      title: "Urgent",
                                      desc: "See a vet within 24 hours",
                                      color: const Color(0xFFF97316),
                                      icon: Icons.warning_rounded,
                                    ),
                                  ),
                                  Expanded(
                                    child: _urgencyItem(
                                      title: "Emergency",
                                      desc: "Go to emergency care immediately",
                                      color: const Color(0xFFEF4444),
                                      icon: Icons.error_rounded,
                                    ),
                                  ),
                                ],
                              ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ================= ABOUT SECTION =================
            Container(
              key: _aboutKey,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
              color: Colors.white,
              child: Column(
                children: [
                  const Text(
                    "About Us",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    constraints: const BoxConstraints(maxWidth: 800),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: const Text(
                      "PetCare+ is a modern pet care management platform designed to simplify and enhance the way pet owners access veterinary services. The system provides a centralized solution for managing pet profiles, booking doctor appointments, and accessing essential pet healthcare services through a user-friendly interface. PetCare+ aims to bridge the gap between pet owners and veterinary professionals by offering a reliable, efficient, and organized digital environment. By integrating structured workflows and intuitive navigation, the platform ensures ease of use for clients while maintaining scalability for future enhancements. The system is developed with a focus on professionalism, trust, and accessibility, making pet healthcare management more convenient and dependable for users.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ================= FOOTER =================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
              color: AppColors.darkBackground,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.pets, color: Colors.white, size: 24),
                      SizedBox(width: 8),
                      Text(
                        "PetCare+",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Professional care for your beloved companion animals.",
                    style: TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "© 2026 PetCare+. All rights reserved.",
                    style: TextStyle(color: Colors.white30, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper navbar link
  Widget _navLink(String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
        ),
        child: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  // Helper drawer item
  Widget _drawerItem(BuildContext context, String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15,
          color: AppColors.textPrimary,
        ),
      ),
      onTap: onTap,
    );
  }

  // Helper service card
  Widget _serviceCard({
    required String title,
    required String desc,
    required String price,
    required IconData icon,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = screenWidth < 430 ? (screenWidth - 48) : 380.0;
    return Container(
      width: cardWidth,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Circular Icon
          Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 28),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            desc,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          Text(
            price,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // Helper urgency guide item
  Widget _urgencyItem({
    required String title,
    required String desc,
    required Color color,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}