import 'package:flutter/material.dart';

class AreaProvider with ChangeNotifier {
  // আপনার ডিফল্ট এরিয়া লিস্ট
  final List<Map<String, dynamic>> _allAreas = [
    {"name": "আমলা পাড়া", "top": 0.32, "left": 0.40},
    {"name": "গোলাপ বাগ", "top": 0.48, "left": 0.55},
    {"name": "দেওয়ান পাড়া", "top": 0.60, "left": 0.35},
    {"name": "বকুলতলা", "top": 0.20, "left": 0.48},
    {"name": "পাথালিয়া", "top": 0.70, "left": 0.45},
    {"name": "নয়া পাড়া", "top": 0.42, "left": 0.25},
    {"name": "শেখের ভিটা", "top": 0.45, "left": 0.52},
    {"name": "বোর্ড ঘর", "top": 0.55, "left": 0.62},
    {"name": "কাচারি পাড়া", "top": 0.52, "left": 0.42},
    {"name": "মনি রাজপুর", "top": 0.25, "left": 0.65},
    {"name": "ফুলবাড়িয়া", "top": 0.15, "left": 0.35},
    {"name": "শাহপুর", "top": 0.38, "left": 0.70},
    {"name": "বোষ পাড়া", "top": 0.65, "left": 0.58},
    {"name": "বেলরিয়া", "top": 0.75, "left": 0.30},
    {"name": "মুকুন্দ বাড়ি", "top": 0.50, "left": 0.72},
    {"name": "ডাক পাড়া", "top": 0.28, "left": 0.28},
    {"name": "সকাল বাজার", "top": 0.82, "left": 0.42},
    {"name": "বজ্রাপুড়", "top": 0.12, "left": 0.55},
    {"name": "মৃধাপাড়া", "top": 0.85, "left": 0.55},
    {"name": "দড়ি পাড়া", "top": 0.45, "left": 0.78},
    {"name": "টিউবওয়েল পাড়", "top": 0.68, "left": 0.20},
    {"name": "নারিকেলি", "top": 0.35, "left": 0.15},
    {"name": "বানিয়া বাজার", "top": 0.78, "left": 0.65},
    {"name": "শরীফপুর", "top": 0.10, "left": 0.42},
  ];

  List<Map<String, dynamic>> get areas => _allAreas;

  // অ্যাডমিন প্যানেল থেকে এরিয়া অ্যাড করার ফাংশন
  void addArea(String name) {
    _allAreas.add({
      "name": name,
      "top": 0.4 + (_allAreas.length * 0.01) % 0.4, // ডাইনামিক পজিশন
      "left": 0.3 + (_allAreas.length * 0.02) % 0.5,
    });
    notifyListeners(); // এটি কল করলে ম্যাপ আপডেট হবে
  }
}