import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import 'package:user_app/main.dart';
import 'package:user_app/gemini_service.dart';
import 'package:user_app/product_details.dart';
import 'package:user_app/viewproducts.dart';

class UserHomePage extends StatefulWidget {
  const UserHomePage({super.key});

  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage>
    with SingleTickerProviderStateMixin {
  static const Color bgBlack = Color(0xFF0A0A0F);
  static const Color darkCard = Color(0xFF141420);
  static const Color gold = Color(0xFFC59A6D);
  static const Color copper = Color(0xFF7A4E2D);
  static const Color glass = Color(0xFF1E1E2E);
  static const Color accent = Color(0xFF6C63FF);

  double uvIndex = 0.0;
  String temperature = "--";
  String locationName = "Detecting location...";
  bool isLoading = true;
  List<dynamic> recommendedProducts = [];
  String? userSkinType;
  String? aiLog;
  String? userName;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  /// 🔑 ADD YOUR OPENWEATHER API KEY HERE
  static const String apiKey = "bf56d5070dcad7762926d846ce133b04";

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _fadeAnim =
        CurvedAnimation(parent: _animController, curve: Curves.easeInOut);
    _animController.forward();
    _initLocationAndWeather();
    _loadUserName();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadUserName() async {
    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        final data = await supabase
            .from('tbl_user')
            .select('user_name')
            .eq('user_id', user.id)
            .single();
        if (mounted) setState(() => userName = data['user_name']);
      }
    } catch (_) {}
  }

  Color _getColorFromName(String name) {
    switch (name.toLowerCase()) {
      case "white":
        return Colors.white;
      case "black":
        return Colors.black;
      case "red":
        return Colors.red;
      case "blue":
        return Colors.blue;
      case "green":
        return Colors.green;
      case "yellow":
        return Colors.yellow;
      case "orange":
        return Colors.orange;
      case "pink":
        return Colors.pink;
      case "purple":
        return Colors.purple;
      case "brown":
        return Colors.brown;
      case "grey":
      case "gray":
        return Colors.grey;
      case "beige":
        return const Color(0xFFF5F5DC);
      case "cream":
        return const Color(0xFFFFFDD0);
      case "navy":
        return const Color(0xFF000080);
      case "maroon":
        return const Color(0xFF800000);
      default:
        return Colors.white24; // fallback
    }
  }

  Map<String, List<String>> _parseAiLog(String text) {
    final sections = {
      "tips": <String>[],
      "products": <String>[],
      "colors": <String>[],
    };

    String current = "";

    for (var line in text.split("\n")) {
      line = line.trim();

      if (line.startsWith("TIPS"))
        current = "tips";
      else if (line.startsWith("PRODUCTS"))
        current = "products";
      else if (line.startsWith("COLORS"))
        current = "colors";
      else if (line.startsWith("-") && current.isNotEmpty) {
        sections[current]!.add(line.replaceFirst("-", "").trim());
      }
    }

    return sections;
  }

  /// 📍 LOCATION (UNCHANGED)
  Future<void> _initLocationAndWeather() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          locationName = "India";
          isLoading = false;
        });
        _fetchWeather(20.5937, 78.9629);
        return;
      }

      Position pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      await _fetchWeather(pos.latitude, pos.longitude);
    } catch (e) {
      setState(() => locationName = "India");
      _fetchWeather(20.5937, 78.9629);
    }
  }

  /// 🌤️ OPENWEATHER API (UPDATED)
 Future<void> _fetchWeather(double lat, double lon) async {
  try {
    final weatherUrl =
        "https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric";

    final uvUrl =
        "https://api.openweathermap.org/data/2.5/uvi?lat=$lat&lon=$lon&appid=$apiKey";

    final weatherRes = await http.get(Uri.parse(weatherUrl));
    final uvRes = await http.get(Uri.parse(uvUrl));

    if (weatherRes.statusCode == 200 && uvRes.statusCode == 200) {
      final weatherData = json.decode(weatherRes.body);
      final uvData = json.decode(uvRes.body);

      setState(() {
        temperature = weatherData['main']['temp'].toString();
        locationName = weatherData['name'] ?? "Unknown";

        /// ✅ REAL UV INDEX (FREE API)
        uvIndex = (uvData['value'] ?? 0).toDouble();
      });

      await _fetchRecommendedProducts();
      _fetchAiLog();
    } else {
      setState(() => isLoading = false);
      debugPrint("UV API Error: ${uvRes.body}");
    }
  } catch (e) {
    debugPrint("Weather Error: $e");
    setState(() => isLoading = false);
  }
}
  /// 📍 GET CITY NAME
  Future<String> _getCityName(double lat, double lon) async {
    try {
      final url =
          "http://api.openweathermap.org/geo/1.0/reverse?lat=$lat&lon=$lon&limit=1&appid=$apiKey";

      final res = await http.get(Uri.parse(url));

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        if (data.isNotEmpty) {
          return data[0]['name'];
        }
      }
    } catch (e) {
      print("City Name Error: $e");
    }

    return "Unknown";
  }

  /// 🤖 AI LOG (UNCHANGED)
  Future<void> _fetchAiLog() async {
    final advice = await GeminiService.getSkinCareAdvice(uvIndex, userSkinType);
    if (mounted) {
      setState(() {
        aiLog = advice;
        isLoading = false;
      });
    }
  }

  /// 🧴 PRODUCTS (UNCHANGED)
  Future<void> _fetchRecommendedProducts() async {
    try {
      final user = supabase.auth.currentUser;

      if (user != null) {
        final d = await supabase
            .from('tbl_user')
            .select('skintype_id')
            .eq('user_id', user.id)
            .maybeSingle();

        userSkinType = d?['skintype_id']?.toString();
      }

      final levelName = _getUvLevel(uvIndex);

      final levelRes = await supabase
          .from('tbl_level')
          .select('level_id')
          .ilike('level_name', '%$levelName%')
          .limit(1);

      List<dynamic> products = [];

      /// 1️⃣ UV BASED
      if (levelRes.isNotEmpty) {
        final uvProducts = await supabase
            .from('tbl_product')
            .select()
            .eq('level_id', levelRes[0]['level_id']);

        products.addAll(uvProducts);
      }

      /// 2️⃣ SKIN TYPE BASED
      if (userSkinType != null) {
        final skinProducts = await supabase
            .from('tbl_product')
            .select()
            .eq('skin_type', userSkinType!);

        products.addAll(skinProducts);
      }

      /// 3️⃣ REMOVE DUPLICATES
      final uniqueProducts =
          {for (var p in products) p['product_id']: p}.values.toList();

      /// 4️⃣ LIMIT TO 8
      final finalList = uniqueProducts.take(8).toList();

      /// 5️⃣ FINAL FALLBACK
      if (finalList.isEmpty) {
        final fallback = await supabase.from('tbl_product').select().limit(8);

        if (mounted) setState(() => recommendedProducts = fallback);
      } else {
        if (mounted) setState(() => recommendedProducts = finalList);
      }

      debugPrint("Final products: ${finalList.length}");
    } catch (e) {
      debugPrint("Product Error: $e");
    }
  }

  /// 🔢 UV LOGIC (UNCHANGED)
  String _getUvLevel(double uv) {
    if (uv <= 2) return "Low";
    if (uv <= 5) return "Moderate";
    if (uv <= 7) return "High";
    if (uv <= 10) return "Very High";
    return "Extreme";
  }

  Color _getUvColor(double uv) {
    if (uv <= 2) return const Color(0xFF4CAF50);
    if (uv <= 5) return const Color(0xFFFFEB3B);
    if (uv <= 7) return const Color(0xFFFF9800);
    if (uv <= 10) return const Color(0xFFF44336);
    return const Color(0xFF9C27B0);
  }

  String _getUvEmoji(double uv) {
    if (uv <= 2) return "😊";
    if (uv <= 5) return "🌤️";
    if (uv <= 7) return "☀️";
    if (uv <= 10) return "🔥";
    return "⚠️";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgBlack,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: RefreshIndicator(
          color: gold,
          backgroundColor: darkCard,
          onRefresh: _initLocationAndWeather,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              /// ── TOP HEADER ──
              SliverToBoxAdapter(child: _buildHeader()),

              /// ── UV HERO CARD ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  child: _buildUVHeroCard(),
                ),
              ),

              /// ── UV GAUGE BAR ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                  child: _buildUVGaugeBar(),
                ),
              ),

              /// ── AI SKIN LOG ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                  child: _buildSection(
                    title: "AI Skin Care Log",
                    icon: Icons.auto_awesome_rounded,
                    child: _buildAiLog(),
                  ),
                ),
              ),

              /// ── RECOMMENDED PRODUCTS ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSectionHeader(
                          "Daily Protection", Icons.spa_rounded),
                      TextButton(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ViewProducts())),
                        child: Text("See All",
                            style:
                                GoogleFonts.outfit(color: gold, fontSize: 13)),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 240,
                  child: isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                              color: gold, strokeWidth: 2))
                      : recommendedProducts.isEmpty
                          ? Center(
                              child: Text("Finding best matches...",
                                  style: GoogleFonts.outfit(
                                      color: Colors.white24)))
                          : ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                              itemCount: recommendedProducts.length,
                              itemBuilder: (ctx, i) =>
                                  _buildProductChip(recommendedProducts[i]),
                            ),
                ),
              ),

              /// ── BOOK A DERM ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
                  child: _buildDoctorBanner(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 55, 24, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [copper.withOpacity(.3), bgBlack],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                userName != null
                    ? "Hello, ${userName!.split(' ')[0]} 👋"
                    : "Hello 👋",
                style: GoogleFonts.outfit(fontSize: 14, color: Colors.white54),
              ),
              const SizedBox(height: 2),
              Text(
                "UV Sense",
                style: GoogleFonts.outfit(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: gold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: glass,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: gold.withOpacity(.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: gold, size: 14),
                    const SizedBox(width: 5),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 120),
                      child: Text(
                        locationName,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                            color: Colors.white70, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUVHeroCard() {
    final uvColor = _getUvColor(uvIndex);
    final uvLevel = _getUvLevel(uvIndex);
    final emoji = _getUvEmoji(uvIndex);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: [uvColor.withOpacity(.25), darkCard],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: uvColor.withOpacity(.35), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: uvColor.withOpacity(.2), blurRadius: 30, spreadRadius: 2),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: isLoading
          ? const SizedBox(
              height: 140,
              child: Center(
                  child:
                      CircularProgressIndicator(color: gold, strokeWidth: 2)),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "$temperature°C",
                          style: GoogleFonts.outfit(
                            fontSize: 60,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: uvColor.withOpacity(.15),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: uvColor.withOpacity(.5)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.wb_sunny_rounded,
                                  color: uvColor, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                "UV $uvLevel · Index ${uvIndex.toStringAsFixed(1)}",
                                style: GoogleFonts.outfit(
                                  color: uvColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: uvColor.withOpacity(.1),
                        border: Border.all(
                            color: uvColor.withOpacity(.3), width: 2),
                      ),
                      child: Center(
                        child:
                            Text(emoji, style: const TextStyle(fontSize: 36)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildUVGaugeBar() {
    final uvColor = _getUvColor(uvIndex);
    final pct = (uvIndex / 11).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: glass,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("UV Exposure Risk",
                  style:
                      GoogleFonts.outfit(color: Colors.white70, fontSize: 13)),
              Text(_getUvLevel(uvIndex),
                  style: GoogleFonts.outfit(
                      color: uvColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 10,
              backgroundColor: Colors.white.withOpacity(.08),
              valueColor: AlwaysStoppedAnimation<Color>(uvColor),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ["Low", "Moderate", "High", "Very High", "Extreme"]
                .map((l) => Text(l,
                    style: GoogleFonts.outfit(
                        color: Colors.white24, fontSize: 10)))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAiLog() {
    if (aiLog == null) {
      return Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(color: gold, strokeWidth: 2),
          ),
          const SizedBox(width: 12),
          Text(
            "Generating personalized advice...",
            style: GoogleFonts.outfit(color: Colors.white38, fontSize: 14),
          ),
        ],
      );
    }

    final data = _parseAiLog(aiLog!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAiSection("Skin Tips", Icons.spa, data["tips"]!),
        const SizedBox(height: 18),
        _buildAiSection(
            "Recommended Products", Icons.shopping_bag, data["products"]!),
        const SizedBox(height: 18),
        _buildColorSection(data["colors"]!),
      ],
    );
  }

  Widget _buildAiSection(String title, IconData icon, List<String> items) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: gold, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.outfit(
                  color: gold,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Text("• ", style: TextStyle(color: Colors.white70)),
                    Expanded(
                      child: Text(
                        e,
                        style: GoogleFonts.outfit(
                          color: Colors.white.withOpacity(.85),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildColorSection(List<String> colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.palette, color: gold, size: 18),
              const SizedBox(width: 8),
              Text(
                "Dress Colors",
                style: GoogleFonts.outfit(
                  color: gold,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            children: colors.map((c) {
              return Chip(
                label: Text(
                  c,
                  style: GoogleFonts.outfit(
                    color: Colors.black, // better contrast
                    fontWeight: FontWeight.w500,
                  ),
                ),
                backgroundColor: _getColorFromName(c),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
      {required String title, required IconData icon, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: glass,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold.withOpacity(.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                    color: gold.withOpacity(.15),
                    borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: gold, size: 16),
              ),
              const SizedBox(width: 10),
              Text(title,
                  style: GoogleFonts.outfit(
                      color: gold, fontWeight: FontWeight.bold, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: gold, size: 18),
        const SizedBox(width: 8),
        Text(title,
            style: GoogleFonts.outfit(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 17)),
      ],
    );
  }

  Widget _buildProductChip(Map p) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetails(product: p),
        ),
      ),
      child: Container(
        width: 150,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: glass,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: gold.withOpacity(.12)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(.3), blurRadius: 10)
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(22)),
              child: p['photo'] != null
                  ? Image.network(p['photo'],
                      height: 120,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                            height: 120,
                            color: darkCard,
                            child: const Icon(Icons.spa_outlined,
                                color: gold, size: 40),
                          ))
                  : Container(
                      height: 120,
                      color: darkCard,
                      child: const Icon(Icons.spa_outlined,
                          color: gold, size: 40)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p['product_name'] ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "₹${p['price']}",
                    style: GoogleFonts.outfit(
                        color: gold, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorBanner() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFFC59A6D), Color(0xFF7A4E2D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
              color: gold.withOpacity(.3),
              blurRadius: 20,
              offset: const Offset(0, 8))
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text("Specialist Care",
                      style: GoogleFonts.outfit(
                          color: Colors.black54,
                          fontSize: 12,
                          fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 8),
                Text("Book a Dermatologist",
                    style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black)),
                const SizedBox(height: 6),
                Text("Expert guidance for your skin type",
                    style: GoogleFonts.outfit(
                        color: Colors.black54, fontSize: 13)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Tap the Dermatologists tab below to book"),
                      behavior: SnackBarBehavior.floating,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: gold,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                  ),
                  child: Text("Book Now →",
                      style: GoogleFonts.outfit(
                          fontWeight: FontWeight.bold, color: gold)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          const Icon(Icons.medical_services_outlined,
              size: 70, color: Colors.black12),
        ],
      ),
    );
  }
}
