import 'package:flutter/material.dart';
import 'booking_page.dart';

class PackageCard extends StatefulWidget {
  final Map<String, dynamic> data;

  const PackageCard({
    super.key,
    required this.data,
  });

  @override
  State<PackageCard> createState() => _PackageCardState();
}

class _PackageCardState extends State<PackageCard> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    final String title = widget.data['title'] ?? 'N/A';
    final String price = widget.data['price'] ?? '0';
    final String speed = widget.data['speed'] ?? '';
    final List<dynamic> features = widget.data['features'] ?? [];
    final bool isPopular = widget.data['isPopular'] ?? false;

    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        transform: isHovered
            ? (Matrix4.identity()..scale(1.02)..translate(0, -8))
            : Matrix4.identity(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // ওয়েব ভিউতে কার্ডকে বড় দেখানোর জন্য উইডথ অনুযায়ী স্কেলিং
            double width = constraints.maxWidth;

            return Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isPopular ? Colors.pinkAccent : Colors.white.withOpacity(0.3),
                      width: isPopular ? 4.0 : 2.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      )
                    ],
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        color: const Color(0xFF5BBCDF),
                        child: Column(
                          children: [
                            // ওপরের হেডিং সেকশন (আরও বড় করা হয়েছে)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 10),
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Color(0xFF0288D1), Color(0xFF2AC1D9)],
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    title.toUpperCase(),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: width * 0.15 > 32 ? 32 : width * 0.15, // ফন্ট সাইজ বাড়ানো হয়েছে
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    speed,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      shadows: [Shadow(color: Colors.black26, blurRadius: 2)],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // ফিচার সেকশন (স্পেস বাড়িয়ে ফুল বক্স কাভার করা হয়েছে)
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                                child: ScrollConfiguration(
                                  behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
                                  child: SingleChildScrollView(
                                    physics: const BouncingScrollPhysics(),
                                    child: Column(
                                      children: features.map((f) => Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 8), // স্পেস বাড়ানো হয়েছে
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Padding(
                                              padding: EdgeInsets.only(top: 4),
                                              child: Icon(Icons.check_circle, color: Colors.black87, size: 18),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                f.toString(),
                                                style: const TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15, // ফিচার ফন্ট বড় করা হয়েছে
                                                  fontWeight: FontWeight.w600,
                                                  height: 1.4,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      )).toList(),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // নিচের প্রাইস ও বাটন সেকশন (নিচে ফিক্সড)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 25),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Divider(color: Colors.black26, thickness: 1.2),
                                  const SizedBox(height: 10),
                                  Text(
                                    "৳$price",
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 36, // প্রাইস অনেক বড় করা হয়েছে
                                    ),
                                  ),
                                  const Text(
                                    "per month",
                                    style: TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.w500),
                                  ),
                                  const SizedBox(height: 20),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 50, // বাটনের উচ্চতা বাড়ানো হয়েছে
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => BookingPage(packageName: title, speed: speed),
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isPopular ? Colors.pinkAccent : const Color(0xFF0288D1),
                                        foregroundColor: Colors.white,
                                        elevation: 5,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                      child: const Text(
                                        "CHOOSE PLAN",
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // পপুলার ট্যাগ
                if (isPopular)
                  Positioned(
                    top: -15,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.pinkAccent,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))],
                        ),
                        child: const Text(
                          "MOST POPULAR",
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}