import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportHub extends StatelessWidget {
  const SupportHub({super.key});

  Future<void> _launchAction(String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      if (await launchUrl(url, mode: LaunchMode.externalApplication)) {
        // Successful
      } else {
        throw 'Could not launch $urlString';
      }
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
      color: const Color(0xFFF1F5F9),
      child: Column(
        children: [
          const Text(
            "Need Instant Help?",
            style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E40AF)),
          ),
          const SizedBox(height: 10),
          const Text("Our support team is available 24/7 to assist you"),
          const SizedBox(height: 50),

          // Wrap ব্যবহার করা হয়েছে যাতে কার্ডগুলো অটোমেটিক সেন্টারে থাকে
          LayoutBuilder(
            builder: (context, constraints) {
              // স্ক্রিন সাইজ অনুযায়ী কার্ডের উইডথ নির্ধারণ
              double cardWidth;
              if (constraints.maxWidth > 1200) {
                cardWidth = (constraints.maxWidth - 100) / 4; // ৪ কলাম
              } else if (constraints.maxWidth > 900) {
                cardWidth = (constraints.maxWidth - 80) / 3;  // ৩ কলাম
              } else if (constraints.maxWidth > 600) {
                cardWidth = (constraints.maxWidth - 60) / 2;  // ২ কলাম
              } else {
                cardWidth = constraints.maxWidth;             // ১ কলাম
              }

              return Wrap(
                spacing: 20, // পাশাপাশি গ্যাপ
                runSpacing: 20, // উপর-নিচ গ্যাপ
                alignment: WrapAlignment.center, // কার্ডগুলোকে সেন্টারে রাখবে
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _buildSupportCard(
                    width: cardWidth,
                    icon: Icons.headset_mic_rounded,
                    title: "Support Hotline",
                    subtitle: "+8809639300300",
                    color: const Color(0xFF1E40AF),
                    onTap: () => _launchAction('tel:+8809639300300'),
                  ),
                  _buildSupportCard(
                    width: cardWidth,
                    icon: Icons.facebook_rounded,
                    title: "Facebook Page",
                    subtitle: "fb.com/hkonline.bd",
                    color: const Color(0xFF1877F2),
                    onTap: () => _launchAction('https://www.facebook.com/hkonline.bd/'),
                  ),
                  _buildSupportCard(
                    width: cardWidth,
                    icon: Icons.chat_bubble_rounded,
                    title: "WhatsApp Help",
                    subtitle: "+8801639331230",
                    color: Colors.green,
                    onTap: () => _launchAction('https://wa.me/8801639331230'),
                  ),
                  _buildSupportCard(
                    width: cardWidth,
                    icon: Icons.phone_android_rounded,
                    title: "Sales Query",
                    subtitle: "+8801639331240",
                    color: Colors.orange.shade800,
                    onTap: () => _launchAction('tel:+8801639331240'),
                  ),
                  _buildSupportCard(
                    width: cardWidth,
                    icon: Icons.location_on_rounded,
                    title: "Office Address",
                    subtitle: "Jamalpur, Bangladesh",
                    color: Colors.redAccent,
                    onTap: () => _launchAction('https://maps.google.com/?q=Jamalpur,Bangladesh'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSupportCard({
    required double width,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: width,
      height: 100, // কার্ডের একটি নির্দিষ্ট উচ্চতা ফিক্সড করা হয়েছে
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Color(0xFF1E293B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}