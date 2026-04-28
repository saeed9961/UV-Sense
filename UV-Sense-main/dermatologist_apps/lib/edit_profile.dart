import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'main.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final nameController = TextEditingController();
  final contactController = TextEditingController();

  bool loading = true;

  File? selectedImage;
  String? existingImageUrl;

  /// Colors
  final Color bgBlack = const Color(0xFF0B0B0B);
  final Color darkCard = const Color(0xFF1A1A1A);
  final Color gold = const Color(0xFFC59A6D);
  final Color copper = const Color(0xFF7A4E2D);
  final Color glass = const Color(0xFF262626);

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  /// 🔥 LOAD PROFILE
  Future<void> loadProfile() async {
    final user = supabase.auth.currentUser;

    final response = await supabase
        .from('tbl_dermatologist')
        .select()
        .eq('dermatologist_id', user!.id)
        .single();

    nameController.text = response['dermatologist_name'];
    contactController.text = response['dermatologist_contact'];
    existingImageUrl = response['dermatologist_photo'];

    setState(() {
      loading = false;
    });
  }

  /// 📂 PICK IMAGE USING FILE PICKER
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

  /// ☁️ UPLOAD IMAGE
  Future<String?> uploadImage(File image) async {
    try {
      final fileName =
          "profile_${DateTime.now().millisecondsSinceEpoch}.jpg";

      await supabase.storage
          .from('profile')
          .upload(fileName, image);

      final publicUrl =
          supabase.storage.from('profile').getPublicUrl(fileName);

      return publicUrl;
    } catch (e) {
      debugPrint("Upload Error: $e");
      return null;
    }
  }

  /// 🔄 UPDATE PROFILE
  Future<void> updateProfile() async {
    final user = supabase.auth.currentUser;

    String? imageUrl = existingImageUrl;

    if (selectedImage != null) {
      imageUrl = await uploadImage(selectedImage!);
    }

    await supabase.from('tbl_dermatologist').update({
      'dermatologist_name': nameController.text,
      'dermatologist_contact': contactController.text,
      'dermatologist_photo': imageUrl,
    }).eq('dermatologist_id', user!.id);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profile Updated")),
    );

    Navigator.pop(context);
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
        title: const Text("Edit Profile"),
        backgroundColor: Colors.black,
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
              ),
              child: Column(
                children: [

                  /// 📸 PROFILE IMAGE
                  GestureDetector(
                    onTap: pickImage,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 55,
                          backgroundImage: selectedImage != null
                              ? FileImage(selectedImage!)
                              : (existingImageUrl != null &&
                                      existingImageUrl != "")
                                  ? NetworkImage(existingImageUrl!)
                                  : null,
                          child: (selectedImage == null &&
                                  (existingImageUrl == null ||
                                      existingImageUrl == ""))
                              ? const Icon(Icons.person, size: 40)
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
                                size: 16, color: Colors.black),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  /// NAME
                  _buildTextField(nameController, "Name"),

                  const SizedBox(height: 20),

                  /// CONTACT
                  _buildTextField(contactController, "Contact",
                      keyboardType: TextInputType.phone),

                  const SizedBox(height: 30),

                  /// UPDATE BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: updateProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: gold,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        "Update",
                        style: TextStyle(color: Colors.black),
                      ),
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

  /// TEXT FIELD
  Widget _buildTextField(
    TextEditingController controller,
    String hintText, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: glass,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}