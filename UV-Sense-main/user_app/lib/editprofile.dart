import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:user_app/main.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {

  /// COLORS
  final Color bgBlack = const Color(0xFF0B0B0B);
  final Color darkCard = const Color(0xFF1A1A1A);
  final Color gold = const Color(0xFFC59A6D);
  final Color copper = const Color(0xFF7A4E2D);
  final Color glass = const Color(0xFF262626);

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final contactController = TextEditingController();

  String? gender;
  bool loading = true;
  bool saving = false;

  File? selectedImage;
  String? existingImageUrl;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  /// 🔥 LOAD USER DATA
  Future<void> _loadProfile() async {
    try {
      final user = supabase.auth.currentUser;

      final data = await supabase
          .from('tbl_user')
          .select()
          .eq('user_id', user!.id)
          .single();

      setState(() {
        nameController.text = data['user_name'] ?? '';
        emailController.text = data['user_email'] ?? '';
        contactController.text = data['user_contact'] ?? '';
        gender = data['user_gender'];
        existingImageUrl = data['user_photo'];
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  /// 📂 PICK IMAGE
  Future<void> pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        selectedImage = File(result.files.single.path!);
      });
    }
  }

  /// ☁️ UPLOAD IMAGE TO SUPABASE
  Future<String?> uploadImage(File image) async {
    try {
      final fileName =
          "user_${DateTime.now().millisecondsSinceEpoch}.jpg";

      await supabase.storage.from('profile').upload(fileName, image);

      final url =
          supabase.storage.from('profile').getPublicUrl(fileName);

      return url;
    } catch (e) {
      debugPrint("Upload error: $e");
      return null;
    }
  }

  /// 🔄 UPDATE PROFILE
  Future<void> _updateProfile() async {
    if (nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Name cannot be empty"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => saving = true);

    try {
      final user = supabase.auth.currentUser;

      String? imageUrl = existingImageUrl;

      if (selectedImage != null) {
        imageUrl = await uploadImage(selectedImage!);
      }

      await supabase.from('tbl_user').update({
        'user_name': nameController.text.trim(),
        'user_contact': contactController.text.trim(),
        'user_gender': gender,
        'user_photo': imageUrl,
      }).eq('user_id', user!.id);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile Updated"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    setState(() => saving = false);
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

    /// ✅ FIXED IMAGE PROVIDER
    ImageProvider? imageProvider;

    if (selectedImage != null) {
      imageProvider = FileImage(selectedImage!);
    } else if (existingImageUrl != null &&
        existingImageUrl!.isNotEmpty) {
      imageProvider = NetworkImage(existingImageUrl!);
    }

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
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(30),
            child: Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: darkCard,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: gold.withOpacity(.4)),
              ),
              child: Column(
                children: [

                  /// 👤 PROFILE IMAGE
                  GestureDetector(
                    onTap: pickImage,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 45,
                          backgroundImage: imageProvider,
                          child: imageProvider == null
                              ? const Icon(Icons.person, size: 35)
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: gold,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.edit,
                                size: 14, color: Colors.black),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    "Edit Profile",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 30),

                  _field(nameController, "Name", Icons.person),
                  const SizedBox(height: 20),

                  _field(emailController, "Email", Icons.email,
                      readOnly: true),
                  const SizedBox(height: 20),

                  _field(contactController, "Contact", Icons.phone),
                  const SizedBox(height: 20),

                  DropdownButtonFormField<String>(
                    value: gender,
                    dropdownColor: darkCard,
                    style: const TextStyle(color: Colors.white),
                    decoration:
                        _inputDecoration("Gender", Icons.person_outline),
                    items: const [
                      DropdownMenuItem(value: "Male", child: Text("Male")),
                      DropdownMenuItem(value: "Female", child: Text("Female")),
                      DropdownMenuItem(value: "Other", child: Text("Other")),
                    ],
                    onChanged: (v) => setState(() => gender = v),
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: saving ? null : _updateProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: gold,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: saving
                          ? const CircularProgressIndicator(
                              color: Colors.black)
                          : const Text("SAVE CHANGES",
                              style: TextStyle(color: Colors.black)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// FIELD UI
  Widget _field(TextEditingController c, String hint, IconData icon,
      {bool readOnly = false}) {
    return TextFormField(
      controller: c,
      readOnly: readOnly,
      style: TextStyle(color: readOnly ? Colors.white54 : Colors.white),
      decoration: _inputDecoration(hint, icon),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white38),
      prefixIcon: Icon(icon, color: gold),
      filled: true,
      fillColor: glass,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    );
  }
}