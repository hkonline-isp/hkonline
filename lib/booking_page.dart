import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BookingPage extends StatefulWidget {
  final String packageName;
  final String speed;

  const BookingPage({super.key, required this.packageName, required this.speed});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();

  String? _selectedArea;
  String? _selectedPackage;
  String _selectedDistrict = 'Jamalpur'; // ডিফল্ট ডিস্ট্রিক্ট সেট করা হয়েছে

  @override
  void initState() {
    super.initState();
    _selectedPackage = "${widget.packageName} - (${widget.speed})";
  }

  void _submitData() async {
    if (_nameController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _selectedArea == null ||
        _selectedPackage == null ||
        _addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("দয়া করে সব প্রয়োজনীয় তথ্য ( * ) পূরণ করুন!"),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await FirebaseFirestore.instance.collection('bookings').add({
        'customerName': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'detailedAddress': _addressController.text.trim(),
        'coverageArea': _selectedArea,
        'district': _selectedDistrict, // ড্রপডাউন থেকে সিলেক্ট করা ডিস্ট্রিক্ট
        'package': _selectedPackage,
        'status': 'New Request',
        'time': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pop(context); // লোডিং বন্ধ
        _showSuccessDialog();
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}"), backgroundColor: Colors.red),
      );
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 80),
            const SizedBox(height: 20),
            const Text("ধন্যবাদ!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text(
              "আপনার আবেদনটি সফলভাবে জমা হয়েছে। আমাদের প্রতিনিধি শীঘ্রই যোগাযোগ করবেন।",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A237E),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text("ওকে", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    bool isMobile = screenWidth < 700;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("New Connection Request", style: TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              height: 100,
              width: double.infinity,
              color: const Color(0xFF1A237E),
              child: const Center(
                child: Text("Register Your High-Speed Fiber Internet",
                    style: TextStyle(color: Colors.white70, fontSize: 16)),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 800),
                    padding: EdgeInsets.all(isMobile ? 20 : 40),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Registration Form",
                            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
                        const SizedBox(height: 30),

                        isMobile
                            ? Column(children: [
                          _buildTextField(_nameController, "Full Name", Icons.person, true),
                          const SizedBox(height: 20),
                          _buildTextField(_phoneController, "Mobile Number", Icons.phone, true, inputType: TextInputType.phone),
                        ])
                            : Row(children: [
                          Expanded(child: _buildTextField(_nameController, "Full Name", Icons.person, true)),
                          const SizedBox(width: 20),
                          Expanded(child: _buildTextField(_phoneController, "Mobile Number", Icons.phone, true, inputType: TextInputType.phone)),
                        ]),

                        const SizedBox(height: 20),
                        _buildTextField(_emailController, "Email Address", Icons.email, false, inputType: TextInputType.emailAddress),
                        const SizedBox(height: 20),
                        _buildDynamicPackageDropdown(),
                        const SizedBox(height: 20),

                        // ডিস্ট্রিক্ট ড্রপডাউন এবং এরিয়া
                        isMobile
                            ? Column(children: [
                          _buildDistrictDropdown(),
                          const SizedBox(height: 20),
                          _buildDynamicAreaDropdown(),
                        ])
                            : Row(children: [
                          Expanded(child: _buildDistrictDropdown()),
                          const SizedBox(width: 20),
                          Expanded(child: _buildDynamicAreaDropdown()),
                        ]),

                        const SizedBox(height: 20),
                        _buildTextField(_addressController, "Detailed Address (Para/Road/House)", Icons.home, true, maxLines: 2),
                        const SizedBox(height: 40),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _submitData,
                            icon: const Icon(Icons.send),
                            label: const Text("SUBMIT REQUEST", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1A237E),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ডিস্ট্রিক্ট ড্রপডাউন ফাংশন
  Widget _buildDistrictDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Your District *", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          isExpanded: true,
          decoration: _inputDecoration(Icons.location_city),
          value: _selectedDistrict,
          items: ['Jamalpur', 'Sherpur', 'Others'].map((dist) {
            return DropdownMenuItem(value: dist, child: Text(dist));
          }).toList(),
          onChanged: (val) => setState(() => _selectedDistrict = val!),
        ),
      ],
    );
  }

  Widget _buildDynamicPackageDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Select Package *", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('packages').snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const LinearProgressIndicator();
            List<String> packages = snapshot.data!.docs.map((doc) {
              var data = doc.data() as Map<String, dynamic>;
              return "${data['title']} - (${data['speed']})";
            }).toList();

            return DropdownButtonFormField<String>(
              isExpanded: true,
              decoration: _inputDecoration(Icons.inventory_2),
              value: _selectedPackage,
              hint: const Text("Select Plan"),
              items: packages.map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
              onChanged: (val) => setState(() => _selectedPackage = val),
            );
          },
        ),
      ],
    );
  }

  Widget _buildDynamicAreaDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Coverage Area *", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('coverage').snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Text("Loading...");
            List<String> areas = snapshot.data!.docs.map((doc) => doc['name'] as String).toList();

            return DropdownButtonFormField<String>(
              isExpanded: true,
              decoration: _inputDecoration(Icons.map),
              value: _selectedArea,
              hint: const Text("-- Select Area --"),
              items: areas.map((area) => DropdownMenuItem(value: area, child: Text(area))).toList(),
              onChanged: (val) => setState(() => _selectedArea = val),
            );
          },
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: const Color(0xFF1A237E)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      fillColor: Colors.grey.shade50,
      filled: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, bool required, {int maxLines = 1, TextInputType inputType = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("$label ${required ? '*' : ''}", style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: inputType,
          decoration: _inputDecoration(icon),
        ),
      ],
    );
  }
}