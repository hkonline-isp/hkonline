import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // ফায়ারবেস কোড ইমপোর্ট
import 'firebase_options.dart'; // ফায়ারবেস কনফিগারেশন ফাইল
import 'home_screen.dart';

void main() async {
  // ১. ফ্লাটার বাইন্ডিং নিশ্চিত করা
  WidgetsFlutterBinding.ensureInitialized();

  // ২. ফায়ারবেস ইনিশিয়ালাইজ করা
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const HKOnlineApp());
}

class HKOnlineApp extends StatelessWidget {
  const HKOnlineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HK Online ISP',
      // ৩. থিম আপডেট (আপনার নতুন সাদা/নীল ডিজাইনের সাথে মিল রেখে)
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC), // হালকা গ্রে/হোয়াইট ব্যাকগ্রাউন্ড
        fontFamily: 'Inter', // যদি ফন্ট ব্যবহার করেন
      ),
      home: const HomeScreen(),
    );
  }
}