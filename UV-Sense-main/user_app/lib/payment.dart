import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:user_app/main.dart';
import 'package:user_app/success.dart';

class PaymentGatewayScreen extends StatefulWidget {
  final int id;
  final int amt;

  const PaymentGatewayScreen({super.key, required this.id, required this.amt});

  @override
  State<PaymentGatewayScreen> createState() =>
      _PaymentGatewayScreenState();
}

class _PaymentGatewayScreenState extends State<PaymentGatewayScreen> {
  final _formKey = GlobalKey<FormState>();

  bool _isProcessing = false;

  final TextEditingController cardNumber = TextEditingController();
  final TextEditingController cardName = TextEditingController();
  final TextEditingController expiry = TextEditingController();
  final TextEditingController cvv = TextEditingController();

  /// 🎨 COLORS (LUXURY THEME)
  final Color bgBlack = const Color(0xFF0B0B0B);
  final Color darkCard = const Color(0xFF1A1A1A);
  final Color gold = const Color(0xFFC59A6D);
  final Color glass = const Color(0xFF262626);

  Future<void> checkout() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isProcessing = true);

    try {
      await supabase
          .from('tbl_cart')
          .update({'cart_status': 1}).eq('booking_id', widget.id);

      await supabase.from('tbl_booking').update({
        'booking_status': 2,
        'booking_amount': widget.amt
      }).eq('id', widget.id);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => PaymentSuccessPage()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Payment Failed")),
      );
      setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgBlack,
      appBar: AppBar(
        backgroundColor: bgBlack,
        elevation: 0,
        title: Text(
          "Secure Payment",
          style: TextStyle(color: gold),
        ),
        iconTheme: IconThemeData(color: gold),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            /// 💳 PREMIUM CARD UI
            _buildLuxuryCard(),

            const SizedBox(height: 30),

            /// FORM
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: darkCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: gold.withOpacity(.2)),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [

                    _field(cardNumber, "Card Number",
                        formatter: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(16),
                          CardFormatter()
                        ],
                        validator: (v) =>
                            v!.replaceAll(" ", "").length != 16
                                ? "Invalid card"
                                : null),

                    const SizedBox(height: 16),

                    _field(cardName, "Card Holder",
                        validator: (v) =>
                            v!.isEmpty ? "Enter name" : null),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _field(expiry, "MM/YY",
                              formatter: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(4),
                                ExpiryFormatter()
                              ],
                              validator: (v) =>
                                  v!.length != 5 ? "Invalid" : null),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _field(cvv, "CVV",
                              obscure: true,
                              formatter: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(3),
                              ],
                              validator: (v) =>
                                  v!.length != 3 ? "Invalid" : null),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    /// 💰 PAY BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _isProcessing ? null : checkout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: gold,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: _isProcessing
                            ? const CircularProgressIndicator(
                                color: Colors.black)
                            : Text(
                                "Pay ₹${widget.amt}",
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      "100% Secure Payment",
                      style: TextStyle(color: Colors.white38),
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  /// 💳 CARD UI
  Widget _buildLuxuryCard() {
    return Container(
      height: 200,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [gold.withOpacity(.9), const Color(0xFF7A4E2D)],
        ),
        boxShadow: [
          BoxShadow(
            color: gold.withOpacity(.4),
            blurRadius: 25,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Icon(Icons.credit_card, color: Colors.black, size: 40),

          const Spacer(),

          Text(
            cardNumber.text.isEmpty
                ? "XXXX XXXX XXXX XXXX"
                : cardNumber.text,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 22,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                cardName.text.isEmpty
                    ? "CARD HOLDER"
                    : cardName.text.toUpperCase(),
                style: const TextStyle(color: Colors.black54),
              ),
              Text(
                expiry.text.isEmpty ? "MM/YY" : expiry.text,
                style: const TextStyle(color: Colors.black54),
              )
            ],
          )
        ],
      ),
    );
  }

  /// 🧾 INPUT FIELD
  Widget _field(
    TextEditingController controller,
    String hint, {
    List<TextInputFormatter>? formatter,
    String? Function(String?)? validator,
    bool obscure = false,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      inputFormatters: formatter,
      style: const TextStyle(color: Colors.white),
      validator: validator,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: hint,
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

/// FORMATTERS
class CardFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue) {

    var text = newValue.text.replaceAll(" ", "");

    if (text.length > 16) return oldValue;

    var newText = "";

    for (int i = 0; i < text.length; i++) {
      if (i % 4 == 0 && i != 0) newText += " ";
      newText += text[i];
    }

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

class ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue) {

    String text = newValue.text.replaceAll("/", "");

    if (text.length > 4) return oldValue;

    if (text.length >= 3) {
      text = "${text.substring(0, 2)}/${text.substring(2)}";
    }

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}