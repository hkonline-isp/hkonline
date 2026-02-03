import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package_card.dart';
import 'client_portal.dart';
import 'speed_test.dart';
import 'top_menu_bar.dart';
import 'custom_footer.dart';
import 'about_section.dart';
import 'coverage_section.dart';
import 'support_hub.dart';
import 'admin_panel.dart';
import 'booking_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tapCount = 0;
  final Color customBgColor = Color.lerp(Colors.white, Colors.black, 0.07)!;

  final GlobalKey _homeKey = GlobalKey();
  final GlobalKey _packageKey = GlobalKey();
  final GlobalKey _coverageKey = GlobalKey();
  final GlobalKey _supportKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _speedTestKey = GlobalKey();

  void _scrollToSection(String value) {
    GlobalKey? targetKey;
    switch (value) {
      case "HOME": targetKey = _homeKey; break;
      case "PACKAGE": targetKey = _packageKey; break;
      case "COVERAGE": targetKey = _coverageKey; break;
      case "SUPPORT": targetKey = _supportKey; break;
      case "ABOUT": targetKey = _aboutKey; break;
      case "SPEED TEST": targetKey = _speedTestKey; break;
      case "BOOKING":
        Navigator.push(context, MaterialPageRoute(builder: (context) => const BookingPage(packageName: '', speed: '')));
        return;
    }

    if (targetKey != null && targetKey.currentContext != null) {
      Scrollable.ensureVisible(
        targetKey.currentContext!,
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    bool isMobile = screenWidth < 800;

    return Scaffold(
      backgroundColor: customBgColor,
      body: Column(
        children: [
          TopMenuBar(onMenuSelect: _scrollToSection),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // ১. হোম ও অফার সেকশন
                  Padding(
                    key: _homeKey,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMainTitle(),
                        const SizedBox(height: 25),
                        _buildDynamicOfferSection(isMobile),
                      ],
                    ),
                  ),

                  // ২. প্যাকেজ সেকশন
                  Padding(
                    key: _packageKey,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.rocket_launch, color: Color(0xFF1E40AF), size: 24),
                            SizedBox(width: 10),
                            Text(
                                "SELECT YOUR PLAN",
                                style: TextStyle(
                                    color: Color(0xFF1E40AF),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.2
                                )
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _buildDynamicPackageGrid(isMobile),
                      ],
                    ),
                  ),

                  const SizedBox(height: 60),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: isMobile
                        ? Column(children: [
                      const ClientPortal(),
                      const SizedBox(height: 30),
                      SpeedTestSection(key: _speedTestKey)
                    ])
                        : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Expanded(flex: 3, child: ClientPortal()),
                          const SizedBox(width: 25),
                          Expanded(flex: 2, child: SpeedTestSection(key: _speedTestKey)),
                        ]
                    ),
                  ),

                  const SizedBox(height: 80),

                  AboutSection(key: _aboutKey, isMobile: isMobile),
                  const SizedBox(height: 20),
                  CoverageSection(key: _coverageKey),
                  const SizedBox(height: 20),
                  SupportHub(key: _supportKey),
                  const CustomFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainTitle() {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            _tapCount++;
            if (_tapCount == 3) {
              _tapCount = 0;
              _showAdminAuthDialog();
            }
          },
          child: Hero(
            tag: 'logo',
            child: Image.asset('assets/images/logo.png', height: 60, errorBuilder: (c, e, s) => const Icon(Icons.wifi, size: 50, color: Color(0xFF1E40AF))),
          ),
        ),
        const SizedBox(width: 15),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("HK ONLINE", style: TextStyle(color: Color(0xFF0F172A), fontSize: 24, fontWeight: FontWeight.w900)),
            Text("ULTRA FAST FIBER INTERNET", style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
          ],
        ),
      ],
    );
  }

  // --- আপডেট করা অফার সেকশন (বক্স কালার লজিকসহ) ---
  Widget _buildDynamicOfferSection(bool isMobile) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('offers').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const SizedBox.shrink();

        return CarouselSlider(
          options: CarouselOptions(
            height: isMobile ? 200 : 280,
            autoPlay: true,
            enlargeCenterPage: true,
            viewportFraction: isMobile ? 1.0 : 0.8,
          ),
          items: snapshot.data!.docs.map((doc) {
            Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
            String type = data['type'] ?? 'Offer';

            // ক্যাটাগরি অনুযায়ী কালার সেট
            List<Color> gradientColors = type == 'Urgent'
                ? [const Color(0xFFDC2626), const Color(0xFF991B1B)] // লাল (Urgent)
                : type == 'Notice'
                ? [const Color(0xFFD97706), const Color(0xFFB45309)] // কমলা (Notice)
                : [const Color(0xFF1E40AF), const Color(0xFF3B82F6)]; // নীল (Offer)

            return Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))],
                gradient: LinearGradient(colors: gradientColors, begin: Alignment.topLeft, end: Alignment.bottomRight),
                image: (data['imageUrl'] != null && data['imageUrl'] != "") ? DecorationImage(
                  image: NetworkImage(data['imageUrl']),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.3), BlendMode.darken),
                ) : null,
              ),
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(25.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(5)),
                          child: Text(type.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(height: 10),
                        Text(data['title'] ?? "", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Text(data['description'] ?? "", maxLines: 2, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 15),
                        if (data['limit'] != null && data['limit'] != "")
                          Text("Limit: ${data['limit']}", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 20, right: 20,
                    child: Text(data['time'] ?? "", style: const TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildDynamicPackageGrid(bool isMobile) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('packages').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("No Packages Available"));

        final docs = snapshot.data!.docs;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: docs.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isMobile ? 1 : 4,
            crossAxisSpacing: 20,
            mainAxisSpacing: 25,
            childAspectRatio: isMobile ? 1.1 : 0.75, // মোবাইল ও পিসির জন্য অ্যাডজাস্ট করা হয়েছে
          ),
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            return PackageCard(data: data); // package_card.dart এই ডাটা রিসিভ করবে
          },
        );
      },
    );
  }

  void _showAdminAuthDialog() {
    final TextEditingController passwordController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Admin Access"),
        content: TextField(
          controller: passwordController,
          obscureText: true,
          decoration: const InputDecoration(hintText: "Enter Admin Password", prefixIcon: Icon(Icons.lock)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (passwordController.text == "admin123") {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminPanel()));
              }
            },
            child: const Text("Login"),
          ),
        ],
      ),
    );
  }
}