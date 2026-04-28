import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:user_app/main.dart';

class ProductDetails extends StatefulWidget {
  final Map product;

  const ProductDetails({super.key, required this.product});

  @override
  State<ProductDetails> createState() => _ProductDetailsState();
}

class _ProductDetailsState extends State<ProductDetails> {

  static const Color bgBlack = Color(0xFF0A0A0F);
  static const Color gold = Color(0xFFC59A6D);
  static const Color glass = Color(0xFF1E1E2E);

  bool isAdding = false;

  /// ✅ FIXED FUNCTION
  Future<void> _addToCart() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login first")),
      );
      return;
    }

    try {
      /// 🔍 FIND ACTIVE BOOKING
      final booking = await supabase
          .from('tbl_booking')
          .select()
          .eq('user_id', user.id)
          .eq('booking_status', 0)
          .maybeSingle();

      int bookingId;

      if (booking != null) {
        bookingId = booking['id'];

        /// 🔍 CHECK EXISTING CART ITEM
        final existing = await supabase
            .from('tbl_cart')
            .select()
            .eq('booking_id', bookingId)
            .eq('product_id', widget.product['product_id'])
            .maybeSingle();

        if (existing != null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Already in cart"),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          return;
        }
      } else {
        /// 🆕 CREATE BOOKING
        final nb = await supabase
            .from('tbl_booking')
            .insert({
              'user_id': user.id,
              'booking_status': 0,
              'booking_amount': 0
            })
            .select()
            .single();

        bookingId = nb['id'];
      }

      /// ➕ INSERT INTO CART
      await supabase.from('tbl_cart').insert({
        'booking_id': bookingId,
        'product_id': widget.product['product_id'],
        'cart_quantity': 1, // ⚠️ ensure this matches DB column
        'cart_status': 0,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Added to cart ✓"),
            backgroundColor: Color(0xFF4CAF50),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }

    } catch (e) {
      debugPrint("Cart error: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      backgroundColor: bgBlack,
      appBar: AppBar(
        backgroundColor: bgBlack,
        elevation: 0,
        title: Text("Product Details",
            style: GoogleFonts.outfit(color: gold)),
        iconTheme: const IconThemeData(color: gold),
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// IMAGE
          Container(
            height: 300,
            width: double.infinity,
            color: glass,
            child: product['photo'] != null
                ? Image.network(product['photo'], fit: BoxFit.cover)
                : const Icon(Icons.image, color: gold, size: 80),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    product['product_name'] ?? "",
                    style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "₹${product['price']}",
                    style: GoogleFonts.outfit(
                        color: gold,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    product['product_description'] ??
                        "No description available",
                    style: GoogleFonts.outfit(
                        color: Colors.white60,
                        fontSize: 14),
                  ),

                  const Spacer(),

                  /// ✅ FIXED BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isAdding
                          ? null
                          : () async {
                              setState(() => isAdding = true);
                              await _addToCart(); // ✅ FIXED CALL
                              setState(() => isAdding = false);
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: gold,
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isAdding
                          ? const CircularProgressIndicator(
                              color: Colors.black)
                          : Text(
                              "Add to Cart",
                              style: GoogleFonts.outfit(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}