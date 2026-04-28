import 'package:admin_apps/sidebar_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'main.dart';

class AdminViewUsers extends StatefulWidget {
  const AdminViewUsers({super.key});

  @override
  State<AdminViewUsers> createState() => _AdminViewUsersState();
}

class _AdminViewUsersState extends State<AdminViewUsers> {
  List users = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    try {
      final response =
          await supabase.from('tbl_user').select().order('user_id');

      setState(() {
        users = response;
        loading = false;
      });
    } catch (e) {
      debugPrint("Fetch error: $e");
      setState(() => loading = false);
    }
  }

  Future<void> updateStatus(String id, int newStatus) async {
    await supabase
        .from('tbl_user')
        .update({'user_status': newStatus}).eq('user_id', id);

    fetchUsers();
  }

  /// 🔹 Helper to get status text
  String getStatusText(int status) {
    switch (status) {
      case 0:
        return "PENDING";
      case 1:
        return "ACCEPTED";
      case 2:
        return "REJECTED";
      default:
        return "UNKNOWN";
    }
  }

  /// 🔹 Helper to get status color
  Color getStatusColor(int status) {
    switch (status) {
      case 0:
        return Colors.orange;
      case 1:
        return Colors.greenAccent;
      case 2:
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const SidebarWrapper(
        title: "Users",
        child: Center(
          child: CircularProgressIndicator(color: Color(0xFFC59A6D)),
        ),
      );
    }

    return SidebarWrapper(
      title: "User Management",
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          int status = user['user_status'] ?? 0;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: ListTile(
              leading: CircleAvatar(
                radius: 25,
                backgroundImage: NetworkImage(
                  user['user_photo'] ??
                      "https://via.placeholder.com/150",
                ),
              ),
              title: Text(
                user['user_name'] ?? 'Unknown User',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user['user_email'] ?? '',
                    style:
                        const TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: getStatusColor(status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      getStatusText(status),
                      style: TextStyle(
                        color: getStatusColor(status),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              /// 🔹 Action Buttons based on status
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (status == 0) ...[
                    /// Approve
                    ElevatedButton(
                      onPressed: () =>
                          updateStatus(user['user_id'], 1),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.greenAccent.withOpacity(0.2),
                        foregroundColor: Colors.greenAccent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text("Accept"),
                    ),
                    const SizedBox(width: 8),

                    /// Reject
                    ElevatedButton(
                      onPressed: () =>
                          updateStatus(user['user_id'], 2),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.redAccent.withOpacity(0.2),
                        foregroundColor: Colors.redAccent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text("Reject"),
                    ),
                  ] else ...[
                    /// Reset to Pending
                    ElevatedButton(
                      onPressed: () =>
                          updateStatus(user['user_id'], 0),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.orange.withOpacity(0.2),
                        foregroundColor: Colors.orange,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text("Reset"),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}