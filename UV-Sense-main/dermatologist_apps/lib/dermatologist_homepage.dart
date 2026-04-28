import 'package:dermatologist_apps/view_appointments.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'main.dart';
import 'dermatologist_myprofile.dart';
import 'package:google_fonts/google_fonts.dart';

class DermatologistHome extends StatefulWidget {
  const DermatologistHome({super.key});

  @override
  State<DermatologistHome> createState() => _DermatologistHomeState();
}

class _DermatologistHomeState extends State<DermatologistHome> {
  static const Color gold = Color(0xFFC59A6D);
  static const Color glass = Color(0xFF1F1F1F);
  static const Color bgBlack = Color(0xFF0B0B0B);

  Map<String, dynamic>? profile;
  List appointments = [];

  int totalCount = 0;
  int pendingCount = 0;
  int acceptedCount = 0;
  double earnings = 0;

  bool loading = true;
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      final doctor = supabase.auth.currentUser;
      if (doctor == null) return;

      final profileData = await supabase
          .from('tbl_dermatologist')
          .select()
          .eq('dermatologist_id', doctor.id)
          .single();

      final appointmentData = await supabase
          .from('tbl_appointment')
          .select('*, tbl_user(user_name,user_photo)')
          .eq('dermatologist_id', doctor.id)
          .order('appointment_date', ascending: false);

      int total = appointmentData.length;
      int pending = appointmentData
          .where((e) => e['appointment_status'] == "pending")
          .length;
      int accepted = appointmentData
          .where((e) => e['appointment_status'] == "accepted")
          .length;

      double earn = accepted * 500;

      setState(() {
        profile = profileData;
        appointments = appointmentData;
        totalCount = total;
        pendingCount = pending;
        acceptedCount = accepted;
        earnings = earn;
        loading = false;
      });
    } catch (e) {
      debugPrint("ERROR: $e");
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: bgBlack,
        body: Center(child: CircularProgressIndicator(color: gold)),
      );
    }

    final pages = [
      _buildDashboard(),
      const DermatologistViewAppointments(),
      const DermatologistMyProfile(),
    ];

    return Scaffold(
      backgroundColor: bgBlack,
      body: pages[currentIndex],
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  /// ================= DASHBOARD =================
  Widget _buildDashboard() {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: fetchData,
        color: gold,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 25),

              _buildNotificationCard(),
              const SizedBox(height: 25),

              _buildStatCards(),
              const SizedBox(height: 25),

              _buildEarningsCard(),
              const SizedBox(height: 30),

              Text(
                "Recent Consultations",
                style: GoogleFonts.outfit(
                  color: gold,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),
              _buildAppointmentsList(),
            ],
          ),
        ),
      ),
    );
  }

  /// ================= HEADER =================
  Widget _buildHeader() {
    final name = profile?['dermatologist_name'] ?? "Doctor";
    final photo = profile?['dermatologist_photo'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Welcome back,",
                style: GoogleFonts.outfit(color: Colors.white54)),
            Text(
              "Dr. $name",
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        CircleAvatar(
          radius: 26,
          backgroundColor: gold,
          child: CircleAvatar(
            radius: 24,
            backgroundImage:
                (photo != null && photo != "") ? NetworkImage(photo) : null,
            child: (photo == null || photo == "")
                ? const Icon(Icons.person)
                : null,
          ),
        ),
      ],
    );
  }

  /// ================= NOTIFICATION =================
  Widget _buildNotificationCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: glass,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(Icons.notifications_active, color: gold),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "You have $pendingCount pending requests",
              style: GoogleFonts.outfit(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  /// ================= STATS =================
  Widget _buildStatCards() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _stat("Total", totalCount, Icons.calendar_today, Colors.blue),
        _stat("Pending", pendingCount, Icons.pending, Colors.orange),
        _stat("Done", acceptedCount, Icons.check, Colors.green),
      ],
    );
  }

  Widget _stat(String title, int value, IconData icon, Color color) {
    return Container(
      width: (MediaQuery.of(context).size.width - 60) / 3,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: glass,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 6),
          Text("$value",
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
          Text(title, style: const TextStyle(color: Colors.white38)),
        ],
      ),
    );
  }

  /// ================= EARNINGS =================
  Widget _buildEarningsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFC59A6D), Color(0xFF7A4E2D)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("₹${earnings.toStringAsFixed(0)}",
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black)),
          const Icon(Icons.currency_rupee, color: Colors.black),
        ],
      ),
    );
  }

  /// ================= PREMIUM CONSULTATION CARDS =================
  Widget _buildAppointmentsList() {
    if (appointments.isEmpty) {
      return const Center(
        child: Text("No appointments",
            style: TextStyle(color: Colors.white38)),
      );
    }

    return Column(
      children: appointments.take(5).map((apt) {
        final user = apt['tbl_user'];
        final status = apt['appointment_status'] ?? "pending";

        Color statusColor = status == "accepted"
            ? Colors.green
            : status == "pending"
                ? Colors.orange
                : Colors.red;

        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: glass,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.4),
                blurRadius: 12,
              )
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundImage: (user?['user_photo'] != null)
                    ? NetworkImage(user['user_photo'])
                    : null,
                child: user?['user_photo'] == null
                    ? const Icon(Icons.person)
                    : null,
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user?['user_name'] ?? "User",
                        style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    Text(
                      "${apt['appointment_date']} • ${apt['appointment_time']}",
                      style: const TextStyle(color: Colors.white38),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                      color: statusColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold),
                ),
              )
            ],
          ),
        );
      }).toList(),
    );
  }

  /// ================= NAV =================
  Widget _buildBottomNav() {
    return BottomNavigationBar(
      backgroundColor: glass,
      selectedItemColor: gold,
      unselectedItemColor: Colors.white30,
      currentIndex: currentIndex,
      onTap: (i) => setState(() => currentIndex = i),
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: "Board"),
        BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: "Visits"),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
      ],
    );
  }
}