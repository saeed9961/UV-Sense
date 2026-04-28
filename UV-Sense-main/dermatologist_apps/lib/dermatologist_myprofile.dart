import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'main.dart';
import 'edit_profile.dart';
import 'change_password.dart';
import 'splash_screen.dart'; // ✅ IMPORTANT

class DermatologistMyProfile extends StatefulWidget {
  const DermatologistMyProfile({super.key});

  @override
  State<DermatologistMyProfile> createState() =>
      _DermatologistMyProfileState();
}

class _DermatologistMyProfileState
    extends State<DermatologistMyProfile> {
  Map<String, dynamic>? profile;
  bool loading = true;

  /// Colors
  final Color bgBlack = const Color(0xFF0B0B0B);
  final Color darkCard = const Color(0xFF1A1A1A);
  final Color gold = const Color(0xFFC59A6D);
  final Color copper = const Color(0xFF7A4E2D);

  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  /// ================= FETCH PROFILE =================
  Future<void> fetchProfile() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) return;

      final response = await supabase
          .from('tbl_dermatologist')
          .select()
          .eq('dermatologist_id', user.id)
          .single();

      if (!mounted) return;

      setState(() {
        profile = response;
        loading = false;
      });
    } catch (e) {
      debugPrint("Profile Error: $e");
      setState(() => loading = false);
    }
  }

  /// ================= LOGOUT =================
  Future<void> _logout() async {
    final confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: darkCard,
        title: const Text("Logout",
            style: TextStyle(color: Colors.white)),
        content: const Text(
          "Are you sure you want to logout?",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Logout",
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      /// SIGN OUT
      await supabase.auth.signOut();

      if (!mounted) return;

      /// 🔥 REDIRECT TO SPLASH (BASED ON YOUR main.dart)
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const SplashScreen()),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Logout failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        backgroundColor: bgBlack,
        body: Center(
          child: CircularProgressIndicator(color: gold),
        ),
      );
    }

    return Scaffold(
      backgroundColor: bgBlack,
      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              bgBlack,
              const Color(0xFF141414),
              copper.withOpacity(.4),
              const Color(0xFF141414),
              bgBlack,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: darkCard,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: gold.withOpacity(.4)),
                boxShadow: [
                  BoxShadow(
                    color: gold.withOpacity(.25),
                    blurRadius: 40,
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(.7),
                    blurRadius: 25,
                    offset: const Offset(0, 15),
                  ),
                ],
              ),
              child: Column(
                children: [
                  /// PROFILE IMAGE
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: gold, width: 2),
                    ),
                    child: CircleAvatar(
                      radius: 55,
                      backgroundColor: Colors.black,
                      backgroundImage:
                          profile?['dermatologist_photo'] != null
                              ? NetworkImage(
                                  profile!['dermatologist_photo'])
                              : null,
                      child: profile?['dermatologist_photo'] == null
                          ? const Icon(Icons.person,
                              color: Colors.white38, size: 40)
                          : null,
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// NAME
                  Text(
                    profile?['dermatologist_name'] ?? "Doctor",
                    style: TextStyle(
                      color: gold,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  /// EMAIL
                  Text(
                    profile?['dermatologist_email'] ?? "",
                    style: const TextStyle(color: Colors.white70),
                  ),

                  const SizedBox(height: 5),

                  /// CONTACT
                  Text(
                    profile?['dermatologist_contact'] ?? "",
                    style: const TextStyle(color: Colors.white70),
                  ),

                  const SizedBox(height: 30),

                  /// DIVIDER
                  Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          gold,
                          Colors.transparent
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// EDIT PROFILE
                  _luxuryTile(
                    icon: Icons.edit,
                    text: "Edit Profile",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EditProfile(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 15),

                  /// CHANGE PASSWORD
                  _luxuryTile(
                    icon: Icons.lock,
                    text: "Change Password",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ChangePassword(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 15),

                  /// LOGOUT
                  _luxuryTile(
                    icon: Icons.logout,
                    text: "Logout",
                    onTap: _logout,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// ================= TILE =================
  Widget _luxuryTile({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF262626),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: gold.withOpacity(.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: gold),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                size: 16, color: Colors.white38),
          ],
        ),
      ),
    );
  }
}