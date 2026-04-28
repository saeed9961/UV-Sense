import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'main.dart';

class MyComplaint extends StatefulWidget {
  const MyComplaint({super.key});

  @override
  State<MyComplaint> createState() => _MyComplaintState();
}

class _MyComplaintState extends State<MyComplaint> {
  final Color bgBlack = const Color(0xFF0B0B0B);
  final Color darkCard = const Color(0xFF1A1A1A);
  final Color gold = const Color(0xFFC59A6D);
  final Color copper = const Color(0xFF7A4E2D);

  final TextEditingController titleController = TextEditingController();
  final TextEditingController contentController = TextEditingController();

  List complaints = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchComplaints();
  }

  /// ================= FETCH =================
  Future<void> fetchComplaints() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final data = await supabase
          .from('tbl_complaint')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      setState(() {
        complaints = data;
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Fetch Error: $e");
      setState(() => isLoading = false);
    }
  }

  /// ================= SUBMIT =================
  Future<void> addComplaint() async {
    if (titleController.text.isEmpty ||
        contentController.text.isEmpty) return;

    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      await supabase.from('tbl_complaint').insert({
        'user_id': user.id,
        'complaint_title': titleController.text.trim(),
        'complaint_content': contentController.text.trim(),
        'complaint_status': 'Pending',
      });

      titleController.clear();
      contentController.clear();

      fetchComplaints(); // 🔥 refresh

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Complaint submitted")),
      );
    } catch (e) {
      debugPrint("Insert Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgBlack,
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
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: fetchComplaints,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// ================= FORM =================
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: darkCard,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "Submit Complaint",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 20),

                        TextField(
                          controller: titleController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: "Title",
                            hintStyle:
                                const TextStyle(color: Colors.white30),
                            filled: true,
                            fillColor: const Color(0xFF262626),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 15),

                        TextField(
                          controller: contentController,
                          maxLines: 4,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: "Complaint Content",
                            hintStyle:
                                const TextStyle(color: Colors.white30),
                            filled: true,
                            fillColor: const Color(0xFF262626),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        ElevatedButton(
                          onPressed: addComplaint,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: gold,
                          ),
                          child: const Text("Submit",
                              style: TextStyle(color: Colors.black)),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  /// ================= LIST =================
                  Text(
                    "My Complaints",
                    style: TextStyle(
                      color: gold,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  if (isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (complaints.isEmpty)
                    const Center(
                      child: Text("No complaints",
                          style: TextStyle(color: Colors.white38)),
                    )
                  else
                    Column(
                      children: complaints.map((c) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 15),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: darkCard,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                c['complaint_title'] ?? "",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                c['complaint_content'] ?? "",
                                style: const TextStyle(
                                    color: Colors.white70),
                              ),

                              const SizedBox(height: 10),

                              /// STATUS
                              Text(
                                "Status: ${c['complaint_status'] ?? 'Pending'}",
                                style: TextStyle(
                                  color: c['complaint_status'] ==
                                          'Replied'
                                      ? Colors.green
                                      : Colors.orange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              /// 🔥 ADMIN REPLY
                              if (c['complaint_reply'] != null &&
                                  c['complaint_reply'] != "")
                                Container(
                                  margin: const EdgeInsets.only(top: 10),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.1),
                                    borderRadius:
                                        BorderRadius.circular(10),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Admin Reply:",
                                        style: TextStyle(
                                          color: Colors.green,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        c['complaint_reply'],
                                        style: const TextStyle(
                                            color: Colors.white),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}