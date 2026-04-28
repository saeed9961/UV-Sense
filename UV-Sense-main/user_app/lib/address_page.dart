import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:user_app/main.dart';
import 'payment.dart';

class AddAddressPage extends StatefulWidget {
  final int bookingId;
  final int amount;

  const AddAddressPage({super.key, required this.bookingId, required this.amount});

  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  final TextEditingController addressController = TextEditingController();

  final Color bgBlack = const Color(0xFF0A0A0F);
  final Color gold = const Color(0xFFC59A6D);

  Future<void> saveAddressAndContinue() async {
    if (addressController.text.isEmpty) return;

    await supabase.from('tbl_booking').update({
      'booking_address': addressController.text,
    }).eq('id', widget.bookingId);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentGatewayScreen(
          id: widget.bookingId,
          amt: widget.amount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgBlack,
      appBar: AppBar(
        backgroundColor: bgBlack,
        title: Text("Delivery Address",
            style: GoogleFonts.outfit(color: gold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: addressController,
              maxLines: 4,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Enter your full delivery address",
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: const Color(0xFF1E1E2E),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: saveAddressAndContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                ),
                child: const Text("Continue to Payment"),
              ),
            )
          ],
        ),
      ),
    );
  }
}       