import 'package:flutter/material.dart';
import 'dart:ui_web' as ui;
import 'dart:html' as html;

class ClientPortal extends StatelessWidget {
  const ClientPortal({super.key});

  @override
  Widget build(BuildContext context) {
    const String viewType = 'portal-view';

    // আইফ্রেম রেজিস্টার করা
    ui.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
      return html.IFrameElement()
        ..src = 'https://portal.hkonline.com.bd/'
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%';
    });

    return Container(
      height: 400, // দুটি বক্সের জন্য একই হাইট
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25), // রাউন্ড বর্ডার
        border: Border.all(color: Colors.grey.withOpacity(0.2), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: Column(
          children: [
            _buildHeader("CLIENT PORTAL", Icons.login_rounded),
            const Expanded(
              child: HtmlElementView(viewType: viewType),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String title, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.03),
        border: Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.1))),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.cyan),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}