import 'dart:async';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:lottie/lottie.dart';
import 'package:user_app/nav.dart';

class PaymentSuccessPage extends StatefulWidget {
  const PaymentSuccessPage({super.key});

  @override
  State<PaymentSuccessPage> createState() =>
      _PaymentSuccessPageState();
}

class _PaymentSuccessPageState extends State<PaymentSuccessPage> {
  late ConfettiController _confettiController;
  late Timer _timer;

  /// 🎨 COLORS (LUXURY THEME)
  final Color bgBlack = const Color(0xFF0B0B0B);
  final Color darkCard = const Color(0xFF1A1A1A);
  final Color gold = const Color(0xFFC59A6D);
  final Color copper = const Color(0xFF7A4E2D);

  @override
  void initState() {
    super.initState();

    _confettiController =
        ConfettiController(duration: const Duration(seconds: 5));

    _confettiController.play();

    _timer = Timer(const Duration(seconds: 5), _navigateToHomepage);
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _timer.cancel();
    super.dispose();
  }

  void _navigateToHomepage() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => Navpage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgBlack,

      body: Stack(
        children: [

          /// 🎇 CONFETTI
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: true,
              colors: [
                gold,
                Colors.white,
                Colors.orange,
                Colors.deepPurple,
              ],
            ),
          ),

          /// 🌌 BACKGROUND GRADIENT
          Container(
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
          ),

          /// 💎 MAIN CARD
          Center(
            child: Padding(
              padding: const EdgeInsets.all(25),
              child: Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: darkCard,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: gold.withOpacity(.4)),
                  boxShadow: [

                    /// GOLD GLOW
                    BoxShadow(
                      color: gold.withOpacity(.3),
                      blurRadius: 40,
                      spreadRadius: 1,
                    ),

                    /// DEPTH
                    BoxShadow(
                      color: Colors.black.withOpacity(.7),
                      blurRadius: 25,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),

                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    /// 🎉 LOTTIE
                    SizedBox(
                      height: 150,
                      child: Lottie.asset(
                        'assets/success.json',
                        repeat: false,
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// TITLE
                    Text(
                      "Payment Successful!",
                      style: TextStyle(
                        color: gold,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),

                    const SizedBox(height: 10),

                    /// SUBTEXT
                    const Text(
                      "Your order has been placed successfully.\nThank you for choosing us.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 25),

                    /// BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _navigateToHomepage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: gold,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: const Text(
                          "Continue",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    /// AUTO REDIRECT TEXT
                    const Text(
                      "Redirecting in 5 seconds...",
                      style: TextStyle(
                        color: Colors.white38,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}