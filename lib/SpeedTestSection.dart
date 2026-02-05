import 'package:flutter/material.dart';
import 'dart:ui_web' as ui;
import 'dart:html' as html;

class SpeedTestSection extends StatefulWidget {
  const SpeedTestSection({super.key});

  @override
  State<SpeedTestSection> createState() => _SpeedTestSectionState();
}

class _SpeedTestSectionState extends State<SpeedTestSection> {
  bool _isTestStarted = false;

  @override
  void initState() {
    super.initState();
    // আইফ্রেমটি ব্যাকগ্রাউন্ডে আগে থেকেই রেজিস্টার করে রাখা হচ্ছে
    ui.platformViewRegistry.registerViewFactory('fast-com-view', (int viewId) {
      return html.IFrameElement()
        ..src = 'https://fast.com/'
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                child: _isTestStarted
                    ? const HtmlElementView(viewType: 'fast-com-view')
                    : _buildSpeedMeterPlaceholder(), // আপনার দেওয়া থিম অনুযায়ী ডিজাইন
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ক্লিক করার আগের স্পিড মিটার থিম
  Widget _buildSpeedMeterPlaceholder() {
    return InkWell(
      onTap: () => setState(() => _isTestStarted = true),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.cyan.shade50, Colors.white],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                // মিটার সার্কেল ডিজাইন
                SizedBox(
                  width: 200,
                  height: 200,
                  child: CircularProgressIndicator(
                    value: 0.7,
                    strokeWidth: 12,
                    backgroundColor: Colors.cyan.withOpacity(0.1),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.cyan),
                  ),
                ),
                // মাঝখানের টেক্সট
                Column(
                  children: [
                    const Text(
                      "950",
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      "Mbps",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.cyan.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                // ক্লিক করার হাতের ইশারা অ্যানিমেশন (Visual hint)
                Positioned(
                  right: 20,
                  bottom: 20,
                  child: Icon(Icons.touch_app, size: 40, color: Colors.cyan.withOpacity(0.5)),
                )
              ],
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.cyan,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Text(
                "TAP TO TEST SPEED",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Icon(Icons.speed, color: Colors.cyan, size: 20),
              SizedBox(width: 10),
              Text(
                "SPEED TEST",
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54),
              ),
            ],
          ),
          if (_isTestStarted)
            IconButton(
              onPressed: () => setState(() => _isTestStarted = false),
              icon: const Icon(Icons.refresh, color: Colors.cyan),
            )
        ],
      ),
    );
  }
}