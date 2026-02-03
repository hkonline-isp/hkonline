import 'package:flutter/material.dart';
import 'dart:async';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart'; // লিঙ্ক ওপেন করার জন্য

class TopMenuBar extends StatefulWidget {
  final Function(String) onMenuSelect;

  const TopMenuBar({super.key, required this.onMenuSelect});

  @override
  State<TopMenuBar> createState() => _TopMenuBarState();
}

class _TopMenuBarState extends State<TopMenuBar> {
  late String _timeString;
  late Timer _timer;

  // ব্যাকগ্রাউন্ড কালার: সাদার ওপর ১২% কালো
  final Color menuBarBg = Color.lerp(Colors.white, Colors.black, 0.12)!;

  @override
  void initState() {
    super.initState();
    _timeString = _formatDateTime(DateTime.now());
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) => _updateTime());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _updateTime() {
    final DateTime now = DateTime.now();
    if (mounted) {
      setState(() { _timeString = _formatDateTime(now); });
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('EEEE, MMM d, yyyy h:mm:ss a').format(dateTime).toUpperCase();
  }

  // পোর্টাল লিঙ্ক ওপেন করার ফাংশন
  Future<void> _launchPortal() async {
    final Uri url = Uri.parse('https://portal.hkonline.com.bd/');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 1, // শ্যাডো কমানোর জন্য এলিভেশন ১ করা হয়েছে
      shadowColor: Colors.black12,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 15),
        decoration: BoxDecoration(
          color: menuBarBg, // সাদার ওপর ১২% কালো
          border: Border(
            bottom: BorderSide(
              color: Colors.black.withOpacity(0.03), // বর্ডার আরও হালকা করা হয়েছে
              width: 0.5,
            ),
          ),
        ),
        child: SafeArea(
          bottom: false,
          top: true,
          child: SizedBox(
            height: 40, // স্লিম দেখানোর জন্য হাইট আরও কমানো হয়েছে
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // ১. ঘড়ি
                Expanded(
                  child: Text(
                    _timeString,
                    maxLines: 1,
                    style: TextStyle(
                        color: Colors.black.withOpacity(0.7),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2
                    ),
                  ),
                ),

                // ২. রাইট সাইড বাটন ও মেনু
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildPortalButton(),
                    const SizedBox(width: 8),
                    _buildHamburgerMenu(),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPortalButton() {
    return InkWell(
      onTap: _launchPortal, // সরাসরি ওয়েবসাইট লিঙ্কে নিয়ে যাবে
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1E40AF), Color(0xFF3B82F6)],
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Row(
          children: [
            Icon(Icons.vpn_key_outlined, color: Colors.white, size: 12),
            SizedBox(width: 5),
            Text(
                "PORTAL",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10)
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHamburgerMenu() {
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      icon: Icon(Icons.menu_open_rounded, color: const Color(0xFF1E293B), size: 22),
      position: PopupMenuPosition.under,
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      onSelected: widget.onMenuSelect,
      itemBuilder: (context) => [
        _menuItem("HOME", Icons.home_rounded),
        _menuItem("PACKAGE", Icons.rocket_launch_rounded),
        _menuItem("BOOKING", Icons.shopping_cart_checkout_rounded),
        _menuItem("SPEED TEST", Icons.speed_rounded),
        _menuItem("COVERAGE", Icons.map_rounded),
        _menuItem("SUPPORT", Icons.support_agent_rounded),
        _menuItem("ABOUT", Icons.business_rounded),
      ],
    );
  }

  PopupMenuItem<String> _menuItem(String title, IconData icon) {
    return PopupMenuItem(
      value: title,
      height: 35,
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF1E40AF)),
          const SizedBox(width: 10),
          Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}