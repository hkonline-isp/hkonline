import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomFooter extends StatelessWidget {
  const CustomFooter({super.key});

  // লিঙ্ক ওপেন করার ফাংশন
  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    bool isMobile = screenWidth < 800;

    return Container(
      width: double.infinity,
      color: const Color(0xFF0A0A0A), // আরও ডিপ ব্ল্যাক শেড
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 40),
      child: Column(
        children: [
          // মেইন কন্টেন্ট
          isMobile
              ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _buildFooterContent(context),
          )
              : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _buildFooterContent(context),
          ),

          const SizedBox(height: 50),
          const Divider(color: Colors.white10),
          const SizedBox(height: 20),

          // কপিরাইট সেকশন
          Text(
            '© HK Online, ${DateTime.now().year}. All rights reserved.',
            style: const TextStyle(color: Colors.white54, fontSize: 14),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildFooterContent(BuildContext context) {
    return [
      // ১. কোম্পানি পরিচিতি ও সোশ্যাল লিঙ্ক
      SizedBox(
        width: 350,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('HK Online',
                style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 20),
            const Text(
              'Broadband internet service provider since 2009. We are committed to providing advanced, high-speed, and bufferless internet access across the division.',
              style: TextStyle(color: Colors.white70, height: 1.6, fontSize: 14),
            ),
            const SizedBox(height: 25),
            Row(
              children: [
                // ফেসবুক লিঙ্ক
                _buildSocialIcon(
                    Icons.facebook,
                        () => _launchURL('https://www.facebook.com/hkonline.bd/')
                ),
                // হোয়াটসঅ্যাপ লিঙ্ক
                _buildSocialIcon(
                    Icons.chat_bubble_outline,
                        () => _launchURL('https://wa.me/8801639331230')
                ),
                // জিমেইল লিঙ্ক
                _buildSocialIcon(
                    Icons.email_outlined,
                        () => _launchURL('mailto:hkonline.bd@gmail.com')
                ),
              ],
            ),
          ],
        ),
      ),

      if (MediaQuery.of(context).size.width < 800) const SizedBox(height: 40),

      // ২. কন্টাক্ট সেকশন
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Contact Us', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 25),
          _buildContactInfo(Icons.phone_in_talk, 'Call: +88 01639 331 230'),
          _buildContactInfo(Icons.mail, 'hkonline.bd@gmail.com'),
          _buildContactInfo(Icons.location_on, 'Jamalpur, Bangladesh'),
        ],
      ),

      if (MediaQuery.of(context).size.width < 800) const SizedBox(height: 40),

      // ৩. কুইক লিঙ্কস
      _buildLinkColumn('Quick Links', ['Home', 'Packages', 'About Us', 'Support']),
    ];
  }

  // কন্টাক্ট ইনফো হেল্পার
  Widget _buildContactInfo(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueAccent, size: 20),
          const SizedBox(width: 15),
          Text(text, style: const TextStyle(color: Colors.white70, fontSize: 15)),
        ],
      ),
    );
  }

  // লিঙ্ক কলাম হেল্পার
  Widget _buildLinkColumn(String title, List<String> links) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 25),
        ...links.map((link) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: () {}, // এখানে ন্যাভিগেশন লজিক দিতে পারেন
            child: Text(link, style: const TextStyle(color: Colors.white70, fontSize: 15)),
          ),
        )).toList(),
      ],
    );
  }

  // সোশ্যাল আইকন হেল্পার
  Widget _buildSocialIcon(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 15),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white10),
        ),
        child: Icon(icon, color: Colors.blueAccent, size: 22),
      ),
    );
  }
}