import 'package:flutter/material.dart';

class AboutSection extends StatelessWidget {
  final bool isMobile;
  const AboutSection({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
      color: Colors.white,
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: isMobile
              ? Column(
            children: [
              _buildAboutImage(),
              const SizedBox(height: 40),
              _buildAboutText(),
            ],
          )
              : Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: _buildAboutImage()),
              const SizedBox(width: 80),
              Expanded(child: _buildAboutText()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAboutImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Image.asset(
        'assets/about_isp.png', // আপনার ইমেজ পাথ
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          height: 400,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.speed_rounded, size: 100, color: Color(0xFF1E40AF)),
        ),
      ),
    );
  }

  Widget _buildAboutText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'About HK Online',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          height: 4,
          width: 60,
          decoration: BoxDecoration(
            color: const Color(0xFF00B0FF),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 30),
        const Text(
          'HK Online is a leading Internet Service Provider dedicated to delivering high-speed, reliable, and affordable fiber connectivity. We thrive for quality and ensure the best interest of our users.',
          style: TextStyle(fontSize: 18, color: Colors.black87, height: 1.6),
        ),
        const SizedBox(height: 20),
        const Text(
          'We will not stop until everyone is satisfied with their digital experience. Our 24/7 support and cutting-edge technology keep you connected to what matters most.',
          style: TextStyle(fontSize: 18, color: Colors.black87, height: 1.6),
        ),
        const SizedBox(height: 40),
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1E40AF),
            padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            elevation: 2,
          ),
          child: const Text(
              'Know More',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)
          ),
        ),
      ],
    );
  }
}