import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'main.dart';

class ChangePassword extends StatefulWidget {
  const ChangePassword({super.key});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {

  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  /// Luxury Colors
  final Color bgBlack = const Color(0xFF0B0B0B);
  final Color darkCard = const Color(0xFF1A1A1A);
  final Color gold = const Color(0xFFC59A6D);
  final Color copper = const Color(0xFF7A4E2D);
  final Color glass = const Color(0xFF262626);

  Future<void> changePassword() async {

    if (passwordController.text != confirmController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Passwords do not match")),
      );
      return;
    }

    await supabase.auth.updateUser(
      UserAttributes(
        password: passwordController.text,
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Password Updated")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context){

    return Scaffold(

      backgroundColor: bgBlack,

      appBar: AppBar(
        title: const Text("Change Password"),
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

              constraints: const BoxConstraints(maxWidth: 400),

              padding: const EdgeInsets.all(25),

              decoration: BoxDecoration(
                color: darkCard,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: gold.withOpacity(.4)),
                boxShadow: [

                  /// Glow
                  BoxShadow(
                    color: gold.withOpacity(.25),
                    blurRadius: 40,
                    spreadRadius: 1,
                  ),

                  /// Depth
                  BoxShadow(
                    color: Colors.black.withOpacity(.7),
                    blurRadius: 25,
                    offset: const Offset(0, 15),
                  ),
                ],
              ),

              child: Column(

                children: [

                  /// Lock Icon
                  Container(
                    height: 80,
                    width: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [gold, copper],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: gold.withOpacity(.6),
                          blurRadius: 30,
                        )
                      ],
                    ),
                    child: const Icon(
                      Icons.lock,
                      size: 35,
                      color: Colors.black,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "Change Password",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// New Password
                  _buildTextField(
                    passwordController,
                    "New Password",
                    obscure: true,
                  ),

                  const SizedBox(height: 20),

                  /// Confirm Password
                  _buildTextField(
                    confirmController,
                    "Confirm Password",
                    obscure: true,
                  ),

                  const SizedBox(height: 30),

                  /// Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: changePassword,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: gold,
                        elevation: 12,
                        shadowColor: gold.withOpacity(.6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        "Update Password",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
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

  /// Luxury TextField
  Widget _buildTextField(
    TextEditingController controller,
    String hintText, {
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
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